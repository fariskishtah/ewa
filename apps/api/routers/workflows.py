from math import ceil

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from pydantic import BaseModel
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload
from arq import create_pool
from arq.connections import RedisSettings

from config import settings
from database import get_db
from deps import get_current_user, require_roles
from middleware.rate_limit import limiter
from models.base import UserRole, WorkflowStatus
from models.user import User
from models.workflow_definition import WorkflowDefinition
from models.workflow_run import WorkflowRun
from schemas.workflow import (
    WorkflowDefinitionCreate,
    WorkflowDefinitionOut,
    TriggerWorkflowRequest,
    WorkflowRunOut,
    WorkflowRunDetail,
    PaginatedResponse,
)

router = APIRouter(prefix="/workflows", tags=["workflows"])


class CloneWorkflowDefinitionRequest(BaseModel):
    name: str
    slug: str
    description: str | None = None
    tags: list[str] | None = None


@router.post(
    "/definitions",
    response_model=WorkflowDefinitionOut,
    status_code=status.HTTP_201_CREATED,
    summary="Create a new workflow definition",
)
@limiter.limit("20/minute")
async def create_workflow_definition(
    request: Request,
    payload: WorkflowDefinitionCreate,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.OPERATOR)),
):
    existing = await db.execute(
        select(WorkflowDefinition).where(WorkflowDefinition.slug == payload.slug)
    )
    if existing.scalar_one_or_none():
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Workflow definition slug already exists",
        )

    workflow = WorkflowDefinition(
        name=payload.name,
        slug=payload.slug,
        description=payload.description,
        version=1,
        is_active=True,
        created_by=current_user.id,
        definition=payload.definition.model_dump(),
        tags=payload.tags,
    )
    db.add(workflow)
    await db.flush()
    await db.refresh(workflow)
    return WorkflowDefinitionOut.model_validate(workflow)


@router.get(
    "/definitions",
    response_model=list[WorkflowDefinitionOut],
    summary="List workflow definitions",
)
async def list_workflow_definitions(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    result = await db.execute(
        select(WorkflowDefinition).order_by(WorkflowDefinition.created_at.desc())
    )
    items = result.scalars().all()
    return [WorkflowDefinitionOut.model_validate(x) for x in items]


@router.get(
    "/definitions/{definition_id}",
    response_model=WorkflowDefinitionOut,
    summary="Get a workflow definition by ID",
)
async def get_workflow_definition(
    definition_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    result = await db.execute(
        select(WorkflowDefinition).where(WorkflowDefinition.id == definition_id)
    )
    item = result.scalar_one_or_none()
    if not item:
        raise HTTPException(status_code=404, detail="Workflow definition not found")
    return WorkflowDefinitionOut.model_validate(item)


@router.post(
    "/definitions/{definition_id}/activate",
    response_model=WorkflowDefinitionOut,
    summary="Activate a workflow definition",
)
async def activate_workflow_definition(
    definition_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.OPERATOR)),
):
    result = await db.execute(
        select(WorkflowDefinition).where(WorkflowDefinition.id == definition_id)
    )
    definition = result.scalar_one_or_none()
    if not definition:
        raise HTTPException(status_code=404, detail="Workflow definition not found")

    definition.is_active = True
    await db.flush()
    await db.refresh(definition)
    return WorkflowDefinitionOut.model_validate(definition)


@router.post(
    "/definitions/{definition_id}/deactivate",
    response_model=WorkflowDefinitionOut,
    summary="Deactivate a workflow definition",
)
async def deactivate_workflow_definition(
    definition_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.OPERATOR)),
):
    result = await db.execute(
        select(WorkflowDefinition).where(WorkflowDefinition.id == definition_id)
    )
    definition = result.scalar_one_or_none()
    if not definition:
        raise HTTPException(status_code=404, detail="Workflow definition not found")

    definition.is_active = False
    await db.flush()
    await db.refresh(definition)
    return WorkflowDefinitionOut.model_validate(definition)


@router.post(
    "/definitions/{definition_id}/clone",
    response_model=WorkflowDefinitionOut,
    status_code=status.HTTP_201_CREATED,
    summary="Clone a workflow definition into a new version-like copy",
)
@limiter.limit("15/minute")
async def clone_workflow_definition(
    request: Request,
    definition_id: str,
    payload: CloneWorkflowDefinitionRequest,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.OPERATOR)),
):
    source_result = await db.execute(
        select(WorkflowDefinition).where(WorkflowDefinition.id == definition_id)
    )
    source = source_result.scalar_one_or_none()
    if not source:
        raise HTTPException(status_code=404, detail="Workflow definition not found")

    existing = await db.execute(
        select(WorkflowDefinition).where(WorkflowDefinition.slug == payload.slug)
    )
    if existing.scalar_one_or_none():
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Workflow definition slug already exists",
        )

    clone = WorkflowDefinition(
        name=payload.name,
        slug=payload.slug,
        description=payload.description if payload.description is not None else source.description,
        version=(source.version or 1) + 1,
        is_active=True,
        created_by=current_user.id,
        definition=source.definition,
        tags=payload.tags if payload.tags is not None else source.tags,
    )
    db.add(clone)
    await db.flush()
    await db.refresh(clone)
    return WorkflowDefinitionOut.model_validate(clone)


@router.post(
    "/definitions/{definition_id}/trigger",
    response_model=WorkflowRunOut,
    status_code=status.HTTP_201_CREATED,
    summary="Trigger a workflow definition and enqueue execution",
)
@limiter.limit("30/minute")
async def trigger_workflow(
    request: Request,
    definition_id: str,
    payload: TriggerWorkflowRequest,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.ADMIN, UserRole.OPERATOR)),
):
    result = await db.execute(
        select(WorkflowDefinition).where(
            WorkflowDefinition.id == definition_id,
            WorkflowDefinition.is_active.is_(True),
        )
    )
    definition = result.scalar_one_or_none()
    if not definition:
        raise HTTPException(status_code=404, detail="Active workflow definition not found")

    entry_point = definition.definition.get("entry_point")
    if not entry_point:
        raise HTTPException(status_code=400, detail="Workflow definition missing entry_point")

    run = WorkflowRun(
        definition_id=definition.id,
        status=WorkflowStatus.PENDING.value,
        triggered_by=current_user.id,
        context=payload.context,
        current_step_id=entry_point,
        status_message="Workflow queued for execution",
    )
    db.add(run)
    await db.flush()
    await db.refresh(run)

    redis = await create_pool(RedisSettings.from_dsn(settings.redis_url))
    await redis.enqueue_job("execute_workflow", str(run.id))
    await redis.close()

    return WorkflowRunOut.model_validate(run)


@router.get(
    "/runs",
    response_model=PaginatedResponse,
    summary="List workflow runs with filters and pagination",
)
async def list_workflow_runs(
    status: str | None = Query(default=None),
    definition_id: str | None = Query(default=None),
    triggered_by: str | None = Query(default=None),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=50, ge=1, le=200),
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    base_stmt = select(WorkflowRun)

    if status:
        base_stmt = base_stmt.where(WorkflowRun.status == status)
    if definition_id:
        base_stmt = base_stmt.where(WorkflowRun.definition_id == definition_id)
    if triggered_by:
        base_stmt = base_stmt.where(WorkflowRun.triggered_by == triggered_by)

    count_stmt = select(func.count()).select_from(base_stmt.subquery())
    total = (await db.execute(count_stmt)).scalar_one()

    stmt = (
        base_stmt
        .order_by(WorkflowRun.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
    )

    result = await db.execute(stmt)
    items = [WorkflowRunOut.model_validate(x) for x in result.scalars().all()]

    return PaginatedResponse(
        items=items,
        total=total,
        page=page,
        page_size=page_size,
        pages=ceil(total / page_size) if total else 0,
    )


@router.get(
    "/runs/{run_id}",
    response_model=WorkflowRunDetail,
    summary="Get a single workflow run with step run details",
)
async def get_workflow_run(
    run_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    result = await db.execute(
        select(WorkflowRun)
        .where(WorkflowRun.id == run_id)
        .options(selectinload(WorkflowRun.step_runs))
    )
    run = result.scalar_one_or_none()
    if not run:
        raise HTTPException(status_code=404, detail="Workflow run not found")
    return WorkflowRunDetail.model_validate(run)
