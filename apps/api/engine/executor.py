from datetime import datetime, timezone
from typing import Any, Optional

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from engine.step_handlers import register_builtin_handlers
from engine.step_handlers.registry import get_handler
from models.base import StepRunStatus, WorkflowStatus
from models.workflow_definition import WorkflowDefinition
from models.workflow_run import WorkflowRun, StepRun
from observability.logging import get_logger, write_audit_log
from observability.metrics import (
    active_workflows_gauge,
    step_execution_total,
    workflow_completed_total,
    workflow_trigger_total,
    workflow_execution_seconds,
    step_execution_seconds,
)

logger = get_logger(__name__)


def _find_step(definition: dict[str, Any], step_id: str) -> Optional[dict[str, Any]]:
    for step in definition.get("steps", []):
        if step.get("id") == step_id:
            return step
    return None


async def _get_existing_step_run(
    db: AsyncSession,
    *,
    run_id: str,
    step_id: str,
) -> Optional[StepRun]:
    result = await db.execute(
        select(StepRun).where(
            StepRun.run_id == run_id,
            StepRun.step_id == step_id,
        )
    )
    return result.scalar_one_or_none()


async def _create_step_run(
    db: AsyncSession,
    *,
    run: WorkflowRun,
    step_definition: dict[str, Any],
) -> StepRun:
    retry_cfg = step_definition.get("retry", {}) or {}
    step_run = StepRun(
        run_id=run.id,
        step_id=step_definition["id"],
        step_name=step_definition["name"],
        step_type=step_definition["type"],
        status=StepRunStatus.RUNNING.value,
        config_snapshot=step_definition,
        input_data=run.context,
        started_at=datetime.now(timezone.utc),
        attempt_number=1,
        max_attempts=retry_cfg.get("max_attempts", 1),
    )
    db.add(step_run)
    await db.flush()
    return step_run


def _observe_workflow_duration(run: WorkflowRun, definition: WorkflowDefinition) -> None:
    if run.created_at and run.completed_at:
        workflow_execution_seconds.labels(workflow_slug=definition.slug).observe(
            (run.completed_at - run.created_at).total_seconds()
        )


def _observe_step_duration(step_run: StepRun) -> None:
    if step_run.started_at and step_run.completed_at:
        step_execution_seconds.labels(step_type=step_run.step_type).observe(
            (step_run.completed_at - step_run.started_at).total_seconds()
        )


async def execute_workflow_run(db: AsyncSession, run_id: str) -> WorkflowRun:
    register_builtin_handlers()

    result = await db.execute(
        select(WorkflowRun)
        .where(WorkflowRun.id == run_id)
        .options(selectinload(WorkflowRun.step_runs))
    )
    run = result.scalar_one_or_none()
    if not run:
        raise ValueError(f"WorkflowRun not found: {run_id}")

    definition_result = await db.execute(
        select(WorkflowDefinition).where(WorkflowDefinition.id == run.definition_id)
    )
    definition = definition_result.scalar_one_or_none()
    if not definition:
        run.status = WorkflowStatus.FAILED.value
        run.status_message = "Workflow definition not found"
        await db.flush()
        return run

    workflow_trigger_total.labels(workflow_slug=definition.slug).inc()
    active_workflows_gauge.inc()

    try:
        while True:
            if run.status == WorkflowStatus.CANCELLED.value:
                await db.flush()
                return run

            if not run.current_step_id:
                run.status = WorkflowStatus.COMPLETED.value
                run.status_message = "Workflow completed"
                run.completed_at = datetime.now(timezone.utc)

                workflow_completed_total.labels(
                    workflow_slug=definition.slug,
                    status=run.status,
                ).inc()
                _observe_workflow_duration(run, definition)

                await write_audit_log(
                    db,
                    action="WORKFLOW_COMPLETED",
                    entity_type="workflow_run",
                    entity_id=run.id,
                    actor_id=run.triggered_by,
                    after_state={
                        "status": run.status,
                        "completed_at": run.completed_at.isoformat() if run.completed_at else None,
                    },
                    run_id=run.id,
                )
                await db.flush()
                return run

            step_definition = _find_step(definition.definition, run.current_step_id)
            if not step_definition:
                run.status = WorkflowStatus.FAILED.value
                run.status_message = f"Step not found in definition: {run.current_step_id}"
                run.completed_at = datetime.now(timezone.utc)

                workflow_completed_total.labels(
                    workflow_slug=definition.slug,
                    status=run.status,
                ).inc()
                _observe_workflow_duration(run, definition)

                await write_audit_log(
                    db,
                    action="WORKFLOW_FAILED",
                    entity_type="workflow_run",
                    entity_id=run.id,
                    actor_id=run.triggered_by,
                    after_state={
                        "status": run.status,
                        "reason": run.status_message,
                    },
                    run_id=run.id,
                )
                await db.flush()
                return run

            existing_step_run = await _get_existing_step_run(
                db,
                run_id=run.id,
                step_id=step_definition["id"],
            )

            if existing_step_run and existing_step_run.status == StepRunStatus.WAITING.value:
                run.status = WorkflowStatus.WAITING_APPROVAL.value
                run.status_message = "Waiting for approval"
                await db.flush()
                return run

            if existing_step_run and existing_step_run.status == StepRunStatus.COMPLETED.value:
                next_step_id = step_definition.get("on_success")
                run.current_step_id = next_step_id
                await db.flush()
                continue

            step_run = existing_step_run or await _create_step_run(
                db,
                run=run,
                step_definition=step_definition,
            )

            if step_run.status == StepRunStatus.FAILED.value and step_run.attempt_number >= step_run.max_attempts:
                next_step_id = step_definition.get("on_failure")
                if next_step_id:
                    run.current_step_id = next_step_id
                    run.status = WorkflowStatus.RUNNING.value
                    run.status_message = f"Following failure path from step: {step_run.step_id}"
                    await db.flush()
                    continue

                run.status = WorkflowStatus.FAILED.value
                run.status_message = f"Step failed with no failure path: {step_run.step_id}"
                run.completed_at = datetime.now(timezone.utc)

                workflow_completed_total.labels(
                    workflow_slug=definition.slug,
                    status=run.status,
                ).inc()
                _observe_workflow_duration(run, definition)

                await write_audit_log(
                    db,
                    action="WORKFLOW_FAILED",
                    entity_type="workflow_run",
                    entity_id=run.id,
                    actor_id=run.triggered_by,
                    after_state={
                        "status": run.status,
                        "reason": run.status_message,
                        "step_id": step_run.step_id,
                    },
                    run_id=run.id,
                )
                await db.flush()
                return run

            step_run.status = StepRunStatus.RUNNING.value
            if not step_run.started_at:
                step_run.started_at = datetime.now(timezone.utc)

            run.status = WorkflowStatus.RUNNING.value
            run.status_message = f"Executing step: {step_definition['id']}"
            await db.flush()

            await write_audit_log(
                db,
                action="STEP_STARTED",
                entity_type="step_run",
                entity_id=step_run.id,
                actor_id=run.triggered_by,
                after_state={
                    "step_id": step_run.step_id,
                    "step_type": step_run.step_type,
                    "status": step_run.status,
                    "attempt_number": step_run.attempt_number,
                    "max_attempts": step_run.max_attempts,
                },
                run_id=run.id,
            )

            handler = get_handler(step_definition["type"])

            try:
                result_payload = await handler.execute(
                    db=db,
                    run=run,
                    step_run=step_run,
                    step_definition=step_definition,
                    context=run.context,
                )
            except Exception as exc:
                step_run.status = StepRunStatus.FAILED.value
                step_run.error_message = str(exc)
                step_run.completed_at = datetime.now(timezone.utc)

                step_execution_total.labels(
                    step_type=step_run.step_type,
                    status=step_run.status,
                ).inc()
                _observe_step_duration(step_run)

                await write_audit_log(
                    db,
                    action="STEP_FAILED",
                    entity_type="step_run",
                    entity_id=step_run.id,
                    actor_id=run.triggered_by,
                    after_state={
                        "step_id": step_run.step_id,
                        "step_type": step_run.step_type,
                        "status": step_run.status,
                        "error_message": step_run.error_message,
                        "attempt_number": step_run.attempt_number,
                        "max_attempts": step_run.max_attempts,
                    },
                    run_id=run.id,
                )

                if step_run.attempt_number < step_run.max_attempts:
                    step_run.attempt_number += 1
                    step_run.status = StepRunStatus.PENDING.value
                    step_run.completed_at = None
                    run.status = WorkflowStatus.RUNNING.value
                    run.status_message = f"Retrying step: {step_run.step_id}"

                    await write_audit_log(
                        db,
                        action="STEP_RETRIED",
                        entity_type="step_run",
                        entity_id=step_run.id,
                        actor_id=run.triggered_by,
                        after_state={
                            "step_id": step_run.step_id,
                            "attempt_number": step_run.attempt_number,
                            "max_attempts": step_run.max_attempts,
                        },
                        run_id=run.id,
                    )

                    await db.flush()
                    continue

                next_step_id = step_definition.get("on_failure")
                if next_step_id:
                    run.current_step_id = next_step_id
                    run.status = WorkflowStatus.RUNNING.value
                    run.status_message = f"Following failure path from step: {step_run.step_id}"
                    await db.flush()
                    continue

                run.status = WorkflowStatus.FAILED.value
                run.status_message = f"Step failed permanently: {step_run.step_id}"
                run.completed_at = datetime.now(timezone.utc)

                workflow_completed_total.labels(
                    workflow_slug=definition.slug,
                    status=run.status,
                ).inc()
                _observe_workflow_duration(run, definition)

                await write_audit_log(
                    db,
                    action="WORKFLOW_FAILED",
                    entity_type="workflow_run",
                    entity_id=run.id,
                    actor_id=run.triggered_by,
                    after_state={
                        "status": run.status,
                        "reason": run.status_message,
                        "step_id": step_run.step_id,
                    },
                    run_id=run.id,
                )
                await db.flush()
                return run

            if step_run.status == StepRunStatus.WAITING.value:
                run.status = WorkflowStatus.WAITING_APPROVAL.value
                run.status_message = "Waiting for approval"

                step_execution_total.labels(
                    step_type=step_run.step_type,
                    status=step_run.status,
                ).inc()

                await db.flush()
                return run

            step_run.status = StepRunStatus.COMPLETED.value
            step_run.output_data = result_payload
            step_run.completed_at = datetime.now(timezone.utc)

            step_execution_total.labels(
                step_type=step_run.step_type,
                status=step_run.status,
            ).inc()
            _observe_step_duration(step_run)

            await write_audit_log(
                db,
                action="STEP_COMPLETED",
                entity_type="step_run",
                entity_id=step_run.id,
                actor_id=run.triggered_by,
                after_state={
                    "step_id": step_run.step_id,
                    "step_type": step_run.step_type,
                    "status": step_run.status,
                    "output": result_payload,
                    "attempt_number": step_run.attempt_number,
                    "max_attempts": step_run.max_attempts,
                },
                run_id=run.id,
            )

            next_step_id = step_definition.get("on_success")
            run.current_step_id = next_step_id
            await db.flush()

    finally:
        try:
            active_workflows_gauge.dec()
        except Exception:
            pass
