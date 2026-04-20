from math import ceil
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from database import get_db
from deps import get_current_user, require_roles
from models.approval import ApprovalRequest
from models.base import UserRole, ApprovalStatus
from models.user import User
from schemas.workflow import ApprovalRequestOut, ApprovalDecisionRequest, PaginatedResponse
from services.approval_decision import decide_approval

router = APIRouter(prefix="/approvals", tags=["approvals"])


@router.get("", response_model=PaginatedResponse)
async def list_approvals(
    status: Optional[str] = Query(default=None),
    run_id: Optional[str] = Query(default=None),
    required_role: Optional[str] = Query(default=None),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=50, ge=1, le=200),
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    base_stmt = select(ApprovalRequest)

    if status:
        base_stmt = base_stmt.where(ApprovalRequest.status == status)
    if run_id:
        base_stmt = base_stmt.where(ApprovalRequest.run_id == run_id)
    if required_role:
        base_stmt = base_stmt.where(ApprovalRequest.required_role == required_role)

    if current_user.role == UserRole.APPROVER.value:
        base_stmt = base_stmt.where(ApprovalRequest.status == ApprovalStatus.PENDING.value)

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


@router.get("/{approval_id}", response_model=ApprovalRequestOut)
async def get_approval(
    approval_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    result = await db.execute(
        select(ApprovalRequest).where(ApprovalRequest.id == approval_id)
    )
    approval = result.scalar_one_or_none()
    if not approval:
        raise HTTPException(status_code=404, detail="Approval request not found")

    return ApprovalRequestOut.model_validate(approval)


@router.post("/{approval_id}/decision", response_model=ApprovalRequestOut)
async def decide_approval_endpoint(
    approval_id: str,
    payload: ApprovalDecisionRequest,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.APPROVER)),
):
    approval = await decide_approval(
        db=db,
        approval_id=approval_id,
        decision=payload.decision.value,
        note=payload.note,
        actor=current_user,
    )
    await db.refresh(approval)
    return ApprovalRequestOut.model_validate(approval)
