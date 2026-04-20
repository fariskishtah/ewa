from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from fastapi import APIRouter, Depends

from database import get_db
from deps import require_roles
from models.approval import ApprovalRequest
from models.base import ApprovalStatus, UserRole
from models.user import User
from models.workflow_definition import WorkflowDefinition
from models.workflow_run import WorkflowRun
from schemas.workflow import ApprovalRequestOut, WorkflowRunOut

router = APIRouter(prefix="/dashboard", tags=["dashboard"])


@router.get("/summary")
async def dashboard_summary(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.OPERATOR, UserRole.APPROVER)),
):
    # Active workflow definitions
    active_definitions_result = await db.execute(
        select(func.count()).select_from(WorkflowDefinition).where(WorkflowDefinition.is_active.is_(True))
    )
    active_definitions = active_definitions_result.scalar_one()

    # Workflow runs by status
    runs_by_status_result = await db.execute(
        select(WorkflowRun.status, func.count())
        .group_by(WorkflowRun.status)
    )
    runs_by_status = {status: count for status, count in runs_by_status_result.all()}

    # Pending approvals
    pending_approvals_result = await db.execute(
        select(func.count()).select_from(ApprovalRequest).where(
            ApprovalRequest.status == ApprovalStatus.PENDING.value
        )
    )
    pending_approvals = pending_approvals_result.scalar_one()

    # Recent runs
    recent_runs_result = await db.execute(
        select(WorkflowRun)
        .order_by(WorkflowRun.created_at.desc())
        .limit(10)
    )
    recent_runs = [WorkflowRunOut.model_validate(x) for x in recent_runs_result.scalars().all()]

    # Recent approvals
    recent_approvals_result = await db.execute(
        select(ApprovalRequest)
        .order_by(ApprovalRequest.created_at.desc())
        .limit(10)
    )
    recent_approvals = [ApprovalRequestOut.model_validate(x) for x in recent_approvals_result.scalars().all()]

    return {
        "active_workflow_definitions": active_definitions,
        "workflow_runs_by_status": runs_by_status,
        "pending_approvals": pending_approvals,
        "recent_runs": recent_runs,
        "recent_approvals": recent_approvals,
    }
