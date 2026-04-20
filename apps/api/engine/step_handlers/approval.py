from datetime import datetime, timedelta, timezone
from typing import Any

from config import settings
from models.approval import ApprovalRequest
from models.base import ApprovalStatus, StepRunStatus, WorkflowStatus
from engine.step_handlers.registry import BaseStepHandler
from observability.logging import write_audit_log


class ApprovalStepHandler(BaseStepHandler):
    step_type = "APPROVAL"

    async def execute(
        self,
        *,
        db,
        run,
        step_run,
        step_definition: dict[str, Any],
        context: dict[str, Any],
    ) -> dict[str, Any]:
        config = step_definition.get("config", {}) or {}

        prompt_message = config.get("message", "Approval required")
        required_role = config.get("required_role", "APPROVER")
        expires_at = datetime.now(timezone.utc) + timedelta(
            hours=settings.default_approval_expire_hours
        )

        approval = ApprovalRequest(
            run_id=run.id,
            step_run_id=step_run.id,
            status=ApprovalStatus.PENDING.value,
            required_role=required_role,
            prompt_message=prompt_message,
            context_snapshot=context,
            expires_at=expires_at,
        )
        db.add(approval)

        step_run.status = StepRunStatus.WAITING.value
        run.status = WorkflowStatus.WAITING_APPROVAL.value
        run.status_message = "Waiting for approval"

        await db.flush()

        await write_audit_log(
            db,
            action="APPROVAL_REQUESTED",
            entity_type="approval_request",
            entity_id=approval.id,
            actor_id=run.triggered_by,
            after_state={
                "run_id": run.id,
                "step_run_id": step_run.id,
                "status": approval.status,
                "required_role": approval.required_role,
                "expires_at": approval.expires_at.isoformat() if approval.expires_at else None,
            },
            run_id=run.id,
        )

        return {
            "status": "WAITING_APPROVAL",
            "approval_request_id": approval.id,
            "required_role": approval.required_role,
            "expires_at": approval.expires_at.isoformat() if approval.expires_at else None,
        }
