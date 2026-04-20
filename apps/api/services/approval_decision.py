from datetime import datetime, timezone

from arq import create_pool
from arq.connections import RedisSettings
from fastapi import HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from config import settings
from models.approval import ApprovalRequest
from models.base import ApprovalStatus, StepRunStatus, WorkflowStatus
from models.workflow_definition import WorkflowDefinition
from models.workflow_run import StepRun, WorkflowRun
from observability.logging import write_audit_log
from observability.metrics import approval_decision_total


async def decide_approval(
    *,
    db: AsyncSession,
    approval_id: str,
    decision: str,
    note: str | None,
    actor,
) -> ApprovalRequest:
    result = await db.execute(
        select(ApprovalRequest).where(ApprovalRequest.id == approval_id)
    )
    approval = result.scalar_one_or_none()
    if not approval:
        raise HTTPException(status_code=404, detail="Approval request not found")

    if approval.status != ApprovalStatus.PENDING.value:
        raise HTTPException(status_code=409, detail="Approval request is not pending")

    step_result = await db.execute(
        select(StepRun).where(StepRun.id == approval.step_run_id)
    )
    step_run = step_result.scalar_one_or_none()
    if not step_run:
        raise HTTPException(status_code=404, detail="Related step run not found")

    run_result = await db.execute(
        select(WorkflowRun).where(WorkflowRun.id == approval.run_id)
    )
    run = run_result.scalar_one_or_none()
    if not run:
        raise HTTPException(status_code=404, detail="Related workflow run not found")

    definition_result = await db.execute(
        select(WorkflowDefinition).where(WorkflowDefinition.id == run.definition_id)
    )
    definition = definition_result.scalar_one_or_none()
    if not definition:
        raise HTTPException(status_code=404, detail="Workflow definition not found")

    step_definition = None
    for step in definition.definition.get("steps", []):
        if step.get("id") == step_run.step_id:
            step_definition = step
            break

    if not step_definition:
        raise HTTPException(status_code=500, detail="Step definition not found")

    approval.status = decision
    approval.decided_by = actor.id
    approval.decided_at = datetime.now(timezone.utc)
    approval.decision_note = note

    approval_decision_total.labels(decision=decision).inc()

    if decision == ApprovalStatus.APPROVED.value:
        step_run.status = StepRunStatus.COMPLETED.value
        step_run.completed_at = datetime.now(timezone.utc)
        run.current_step_id = step_definition.get("on_approve")
        run.status = WorkflowStatus.RUNNING.value if run.current_step_id else WorkflowStatus.COMPLETED.value
        run.status_message = "Approval granted"
        if run.status == WorkflowStatus.COMPLETED.value:
            run.completed_at = datetime.now(timezone.utc)
    else:
        step_run.status = StepRunStatus.FAILED.value
        step_run.completed_at = datetime.now(timezone.utc)
        run.current_step_id = step_definition.get("on_reject")
        if run.current_step_id:
            run.status = WorkflowStatus.RUNNING.value
            run.status_message = "Approval rejected, following reject path"
        else:
            run.status = WorkflowStatus.FAILED.value
            run.status_message = "Approval rejected"
            run.completed_at = datetime.now(timezone.utc)

    await write_audit_log(
        db,
        action="APPROVAL_DECIDED",
        entity_type="approval_request",
        entity_id=approval.id,
        actor_id=actor.id,
        actor_email=actor.email,
        after_state={
            "decision": approval.status,
            "note": approval.decision_note,
            "run_id": run.id,
            "step_run_id": step_run.id,
        },
        run_id=run.id,
    )

    await write_audit_log(
        db,
        action="STEP_COMPLETED" if decision == ApprovalStatus.APPROVED.value else "STEP_FAILED",
        entity_type="step_run",
        entity_id=step_run.id,
        actor_id=actor.id,
        actor_email=actor.email,
        after_state={
            "status": step_run.status,
            "step_id": step_run.step_id,
            "decision": decision,
        },
        run_id=run.id,
    )

    await db.flush()

    if run.status == WorkflowStatus.RUNNING.value and run.current_step_id:
        redis = await create_pool(RedisSettings.from_dsn(settings.redis_url))
        await redis.enqueue_job("resume_workflow", str(run.id))
        await redis.close()

    return approval
