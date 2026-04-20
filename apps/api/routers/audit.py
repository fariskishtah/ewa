from math import ceil
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from database import get_db
from deps import get_current_user
from models.audit_log import AuditLog
from models.user import User
from schemas.workflow import AuditLogOut, PaginatedResponse

router = APIRouter(prefix="/audit", tags=["audit"])


@router.get("/logs", response_model=PaginatedResponse)
async def list_audit_logs(
    run_id: Optional[str] = Query(default=None),
    entity_type: Optional[str] = Query(default=None),
    entity_id: Optional[str] = Query(default=None),
    action: Optional[str] = Query(default=None),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=50, ge=1, le=200),
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    base_stmt = select(AuditLog)

    if run_id:
        base_stmt = base_stmt.where(AuditLog.run_id == run_id)
    if entity_type:
        base_stmt = base_stmt.where(AuditLog.entity_type == entity_type)
    if entity_id:
        base_stmt = base_stmt.where(AuditLog.entity_id == entity_id)
    if action:
        base_stmt = base_stmt.where(AuditLog.action == action)

    count_stmt = select(func.count()).select_from(base_stmt.subquery())
    total = (await db.execute(count_stmt)).scalar_one()

    stmt = (
        base_stmt
        .order_by(AuditLog.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
    )

    result = await db.execute(stmt)
    items = [AuditLogOut.model_validate(x) for x in result.scalars().all()]

    return PaginatedResponse(
        items=items,
        total=total,
        page=page,
        page_size=page_size,
        pages=ceil(total / page_size) if total else 0,
    )


@router.get("/logs/{log_id}", response_model=AuditLogOut)
async def get_audit_log(
    log_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    result = await db.execute(
        select(AuditLog).where(AuditLog.id == log_id)
    )
    item = result.scalar_one_or_none()
    if not item:
        raise HTTPException(status_code=404, detail="Audit log not found")
    return AuditLogOut.model_validate(item)
