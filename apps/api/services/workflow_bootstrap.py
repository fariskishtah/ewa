from datetime import datetime, timedelta, timezone
from typing import Any, Dict, Optional

from sqlalchemy.ext.asyncio import AsyncSession

from config import settings
from models.approval import ApprovalRequest
from models.audit_log import AuditLog
from models.base import ApprovalStatus, AuditAction, StepRunStatus, WorkflowStatus
from models.user import User
from models.workflow_definition import WorkflowDefinition
from models.workflow_run import StepRun, WorkflowRun


def _find_step(definition: Dict[str, Any], step_id: str) -> Optional[Dict[str, Any]]:
    for step in definition.get("steps", []):
        if step.get("id") == step_id:
            return step
    return None


async def bootstrap_run(
    db: AsyncSession,
    run: WorkflowRun,
    definition: WorkflowDefinition,
    actor: User,
) -> WorkflowRun:
    step_id = run.current_step_id
    if not step_id:
        run.status = WorkflowStatus.FAILED.value
        run.status_message = "Missing current_step_id"
        db.add(
            AuditLog(
                action=AuditAction.WORKFLOW_FAILED.value,
                entity_type="workflow_run",
                entity_id=run.id,
                actor_id=actor.id,
                actor_email=actor.email,
                run_id=run.id,
                after_state={"status": run.status, "reason": run.status_message},
            )
        )
        await db.flush()
        return run

    step_def = _find_step(definition.definition, step_id)
    if not step_def:
        run.status = WorkflowStatus.FAILED.value
        run.status_message = f"Step '{step_id}' not found in definition"
        db.add(
            AuditLog(
                action=AuditAction.WORKFLOW_FAILED.value,
                entity_type="workflow_run",
                entity_id=run.id,
                actor_id=actor.id,
                actor_email=actor.email,
                run_id=run.id,
                after_state={"status": run.status, "reason": run.status_message},
            )
        )
        await db.flush()
        return run

    step_run = StepRun(
        run_id=run.id,
        step_id=step_def["id"],
        step_name=step_def["name"],
        step_type=step_def["type"],
        status=StepRunStatus.WAITING.value if step_def["type"] == "APPROVAL" else StepRunStatus.PENDING.value,
        config_snapshot=step_def,
        input_data=run.context,
        max_attempts=step_def.get("retry", {}).get("max_attempts", 1),
    )
    db.add(step_run)
    await db.flush()

    db.add(
        AuditLog(
            action=AuditAction.WORKFLOW_TRIGGERED.value,
            entity_type="workflow_run",
            entity_id=run.id,
            actor_id=actor.id,
            actor_email=actor.email,
            run_id=run.id,
            after_state={
                "status": run.status,
                "current_step_id": run.current_step_id,
            },
        )
    )

    db.add(
        AuditLog(
            action=AuditAction.STEP_STARTED.value,
            entity_type="step_run",
            entity_id=step_run.id,
            actor_id=actor.id,
            actor_email=actor.email,
            run_id=run.id,
            after_state={
                "step_id": step_run.step_id,
                "step_type": step_run.step_type,
                "status": step_run.status,
            },
        )
    )

    if step_def["type"] == "APPROVAL":
        prompt_message = step_def.get("config", {}).get("message", "Approval required")
        expires_at = datetime.now(timezone.utc) + timedelta(hours=settings.default_approval_expire_hours)

        approval = ApprovalRequest(
            run_id=run.id,
            step_run_id=step_run.id,
            status=ApprovalStatus.PENDING.value,
            required_role="APPROVER",
            prompt_message=prompt_message,
            context_snapshot=run.context,
            expires_at=expires_at,
        )
        db.add(approval)

        run.status = WorkflowStatus.WAITING_APPROVAL.value
        run.status_message = "Waiting for approval"

        db.add(
            AuditLog(
                action=AuditAction.APPROVAL_REQUESTED.value,
                entity_type="approval_request",
                entity_id=approval.id,
                actor_id=actor.id,
                actor_email=actor.email,
                run_id=run.id,
                after_state={
                    "status": approval.status,
                    "required_role": approval.required_role,
                    "expires_at": expires_at.isoformat(),
                },
            )
        )
    else:
        run.status = WorkflowStatus.RUNNING.value
        run.status_message = "Initial step created"

    await db.flush()
    return run
