from math import ceil

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from database import get_db
from deps import get_current_user, require_roles
from models.approval import ApprovalRequest
from models.base import ApprovalStatus, UserRole
from models.user import User
from schemas.workflow import ApprovalDecisionRequest, ApprovalRequestOut, PaginatedResponse
from services.approval_decision import decide_approval

router = APIRouter(prefix="/approvals", tags=["approvals"])


@router.get(
    "",
    response_model=PaginatedResponse,
    summary="List approval requests",
    description="Return approval requests with optional status filtering and pagination for the approvals inbox.",
)
async def list_approvals(
    status: str | None = Query(default=None),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=50, ge=1, le=200),
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    base_stmt = select(ApprovalRequest)

    if status:
      base_stmt = base_stmt.where(ApprovalRequest.status == status)

    count_stmt = select(func.count()).select_from(base_stmt.subquery())
    total = (await db.execute(count_stmt)).scalar_one()

    stmt = (
        base_stmt
        .order_by(ApprovalRequest.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
    )

    result = await db.execute(stmt)
    items = [ApprovalRequestOut.model_validate(x) for x in result.scalars().all()]

    return PaginatedResponse(
        items=items,
        total=total,
        page=page,
        page_size=page_size,
        pages=ceil(total / page_size) if total else 0,
    )


@router.get(
    "/{approval_id}",
    response_model=ApprovalRequestOut,
    summary="Get approval request detail",
    description="Return a single approval request including status, context snapshot, and decision fields.",
)
async def get_approval(
    approval_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    result = await db.execute(select(ApprovalRequest).where(ApprovalRequest.id == approval_id))
    approval = result.scalar_one_or_none()
    if not approval:
        raise HTTPException(status_code=404, detail="Approval request not found")
    return ApprovalRequestOut.model_validate(approval)


@router.post(
    "/{approval_id}/decision",
    response_model=ApprovalRequestOut,
    status_code=status.HTTP_200_OK,
    summary="Approve or reject a request",
    description="Persist an approval decision, update the approval status, and enqueue workflow continuation when applicable.",
)
async def approval_decision(
    approval_id: str,
    payload: ApprovalDecisionRequest,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.APPROVER)),
):
    approval = await decide_approval(
        db=db,
        approval_id=approval_id,
        decision=ApprovalStatus(payload.decision),
        note=payload.note,
        actor=current_user,
    )
    return ApprovalRequestOut.model_validate(approval)
