from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from database import get_db
from deps import get_current_user
from models.approval import ApprovalRequest
from models.audit_log import AuditLog
from models.base import ApprovalStatus
from models.user import User
from models.workflow_definition import WorkflowDefinition
from models.workflow_run import WorkflowRun

router = APIRouter(prefix="/dashboard", tags=["dashboard"])


@router.get(
    "/summary",
    summary="Return dashboard summary metrics",
    description="Aggregated counters for users, definitions, runs, approvals, audit events, status distribution, recent runs, and recent approvals.",
)
async def dashboard_summary(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    users_total = (await db.execute(select(func.count()).select_from(User))).scalar_one()
    definitions_total = (await db.execute(select(func.count()).select_from(WorkflowDefinition))).scalar_one()
    active_definitions = (
        await db.execute(
            select(func.count()).select_from(WorkflowDefinition).where(WorkflowDefinition.is_active.is_(True))
        )
    ).scalar_one()
    runs_total = (await db.execute(select(func.count()).select_from(WorkflowRun))).scalar_one()
    approvals_total = (await db.execute(select(func.count()).select_from(ApprovalRequest))).scalar_one()
    audit_total = (await db.execute(select(func.count()).select_from(AuditLog))).scalar_one()

    pending_approvals = (
        await db.execute(
            select(func.count())
            .select_from(ApprovalRequest)
            .where(ApprovalRequest.status == ApprovalStatus.PENDING.value)
        )
    ).scalar_one()

    status_rows = (
        await db.execute(
            select(WorkflowRun.status, func.count())
            .group_by(WorkflowRun.status)
            .order_by(WorkflowRun.status.asc())
        )
    ).all()

    workflow_runs_by_status = {status: count for status, count in status_rows}
    known_run_states = len(workflow_runs_by_status)

    recent_runs_rows = (
        await db.execute(
            select(WorkflowRun)
            .order_by(WorkflowRun.created_at.desc())
            .limit(8)
        )
    ).scalars().all()

    recent_runs = [
        {
            "id": str(run.id),
            "definition_id": str(run.definition_id),
            "status": run.status,
            "request_id": (run.context or {}).get("request_id"),
            "status_message": run.status_message,
            "current_step_id": run.current_step_id,
            "created_at": run.created_at.isoformat() if run.created_at else None,
            "updated_at": run.updated_at.isoformat() if run.updated_at else None,
            "completed_at": run.completed_at.isoformat() if run.completed_at else None,
        }
        for run in recent_runs_rows
    ]

    recent_approvals_rows = (
        await db.execute(
            select(ApprovalRequest)
            .order_by(ApprovalRequest.created_at.desc())
            .limit(8)
        )
    ).scalars().all()

    recent_approvals = [
        {
            "id": str(item.id),
            "run_id": str(item.run_id),
            "step_run_id": str(item.step_run_id),
            "status": item.status,
            "required_role": item.required_role,
            "prompt_message": item.prompt_message,
            "decision_note": item.decision_note,
            "expires_at": item.expires_at.isoformat() if item.expires_at else None,
            "created_at": item.created_at.isoformat() if item.created_at else None,
        }
        for item in recent_approvals_rows
    ]

    return {
        "users_total": users_total,
        "definitions_total": definitions_total,
        "active_definitions": active_definitions,
        "runs_total": runs_total,
        "approvals_total": approvals_total,
        "pending_approvals": pending_approvals,
        "known_run_states": known_run_states,
        "audit_total": audit_total,
        "workflow_runs_by_status": workflow_runs_by_status,
        "recent_runs": recent_runs,
        "recent_approvals": recent_approvals,
    }
