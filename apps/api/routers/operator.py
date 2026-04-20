from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from arq import create_pool
from arq.connections import RedisSettings

from config import settings
from database import get_db
from deps import require_roles
from models.base import UserRole, WorkflowStatus
from models.user import User
from models.workflow_run import WorkflowRun
from observability.logging import write_audit_log
from schemas.workflow import WorkflowRunOut

router = APIRouter(prefix="/operator", tags=["operator"])


@router.get("/runs/{run_id}", response_model=WorkflowRunOut)
async def operator_get_run(
    run_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.OPERATOR)),
):
    result = await db.execute(
        select(WorkflowRun).where(WorkflowRun.id == run_id)
    )
    run = result.scalar_one_or_none()
    if not run:
        raise HTTPException(status_code=404, detail="Workflow run not found")
    return WorkflowRunOut.model_validate(run)


@router.post("/runs/{run_id}/resume", response_model=WorkflowRunOut)
async def operator_resume_run(
    run_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.OPERATOR)),
):
    result = await db.execute(
        select(WorkflowRun).where(WorkflowRun.id == run_id)
    )
    run = result.scalar_one_or_none()
    if not run:
        raise HTTPException(status_code=404, detail="Workflow run not found")

    redis = await create_pool(RedisSettings.from_dsn(settings.redis_url))
    await redis.enqueue_job("resume_workflow", str(run.id))
    await redis.close()

    return WorkflowRunOut.model_validate(run)


@router.post("/runs/{run_id}/retry", response_model=WorkflowRunOut)
async def operator_retry_run(
    run_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.OPERATOR)),
):
    result = await db.execute(
        select(WorkflowRun).where(WorkflowRun.id == run_id)
    )
    run = result.scalar_one_or_none()
    if not run:
        raise HTTPException(status_code=404, detail="Workflow run not found")

    redis = await create_pool(RedisSettings.from_dsn(settings.redis_url))
    await redis.enqueue_job("execute_workflow", str(run.id))
    await redis.close()

    return WorkflowRunOut.model_validate(run)


@router.post("/runs/{run_id}/cancel", response_model=WorkflowRunOut)
async def operator_cancel_run(
    run_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.OPERATOR)),
):
    result = await db.execute(
        select(WorkflowRun).where(WorkflowRun.id == run_id)
    )
    run = result.scalar_one_or_none()
    if not run:
        raise HTTPException(status_code=404, detail="Workflow run not found")

    if run.status in (
        WorkflowStatus.COMPLETED.value,
        WorkflowStatus.FAILED.value,
        WorkflowStatus.CANCELLED.value,
    ):
        raise HTTPException(
            status_code=409,
            detail=f"Cannot cancel run in terminal state: {run.status}",
        )

    run.status = WorkflowStatus.CANCELLED.value
    run.status_message = "Cancelled by operator"
    run.completed_at = datetime.now(timezone.utc)

    await write_audit_log(
        db,
        action="WORKFLOW_CANCELLED",
        entity_type="workflow_run",
        entity_id=run.id,
        actor_id=current_user.id,
        actor_email=current_user.email,
        after_state={
            "status": run.status,
            "status_message": run.status_message,
            "completed_at": run.completed_at.isoformat(),
        },
        run_id=run.id,
    )

    await db.flush()
    await db.refresh(run)
    return WorkflowRunOut.model_validate(run)
