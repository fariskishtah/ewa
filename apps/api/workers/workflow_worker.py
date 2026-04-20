from arq.connections import RedisSettings
from sqlalchemy import select

from config import settings
from database import async_session_factory
from engine.executor import execute_workflow_run
from models.approval import ApprovalRequest
from models.base import ApprovalStatus, WorkflowStatus
from observability.logging import get_logger, write_audit_log

logger = get_logger(__name__)


async def execute_workflow(ctx, run_id: str) -> dict:
    async with async_session_factory() as db:
        run = await execute_workflow_run(db, run_id)
        await db.commit()
        return {
            "run_id": run.id,
            "status": run.status,
            "current_step_id": run.current_step_id,
        }


async def resume_workflow(ctx, run_id: str) -> dict:
    async with async_session_factory() as db:
        run = await execute_workflow_run(db, run_id)
        await db.commit()
        return {
            "run_id": run.id,
            "status": run.status,
            "current_step_id": run.current_step_id,
        }


async def expire_approvals(ctx) -> dict:
    async with async_session_factory() as db:
        result = await db.execute(
            select(ApprovalRequest).where(
                ApprovalRequest.status == ApprovalStatus.PENDING.value
            )
        )
        approvals = result.scalars().all()

        expired_count = 0
        for approval in approvals:
            if approval.is_expired:
                approval.status = ApprovalStatus.EXPIRED.value
                expired_count += 1

                await write_audit_log(
                    db,
                    action="APPROVAL_EXPIRED",
                    entity_type="approval_request",
                    entity_id=approval.id,
                    run_id=approval.run_id,
                    after_state={"status": approval.status},
                )

        await db.commit()
        return {"expired_count": expired_count}


class WorkerSettings:
    functions = [
        execute_workflow,
        resume_workflow,
        expire_approvals,
    ]
    redis_settings = RedisSettings.from_dsn(settings.redis_url)
    cron_jobs = []
