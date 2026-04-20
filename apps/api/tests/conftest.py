import os
import sys
from pathlib import Path
from collections.abc import AsyncGenerator
from datetime import datetime, timedelta, timezone
from uuid import uuid4

import pytest
from httpx import ASGITransport, AsyncClient
from sqlalchemy import delete
from sqlalchemy.ext.asyncio import AsyncSession

ROOT_DIR = Path(__file__).resolve().parents[1]
if str(ROOT_DIR) not in sys.path:
    sys.path.insert(0, str(ROOT_DIR))

# Force test env values before importing app/database/config
os.environ["ENVIRONMENT"] = "test"
os.environ["DEBUG"] = "false"
os.environ["USE_MOCK_INTEGRATIONS"] = "true"
os.environ["SECRET_KEY"] = "test-secret-key"
os.environ["DATABASE_URL"] = "postgresql+asyncpg://ewa:ewa_dev_pass@postgres:5432/workflow_agent_test"
os.environ["REDIS_URL"] = "redis://redis:6379/15"
os.environ["CORS_ORIGINS"] = "*"
os.environ["SEED_ADMIN_EMAIL"] = "admin@example.com"
os.environ["SEED_ADMIN_PASSWORD"] = "Admin1234!"
os.environ["SEED_ADMIN_FULL_NAME"] = "System Admin"

from auth.security import hash_password, create_access_token  # noqa: E402
from config import settings  # noqa: E402
from database import Base, engine, async_session_factory  # noqa: E402
from main import app  # noqa: E402
from models.approval import ApprovalRequest  # noqa: E402
from models.audit_log import AuditLog  # noqa: E402
from models.base import ApprovalStatus, UserRole, WorkflowStatus  # noqa: E402
from models.user import User  # noqa: E402
from models.workflow_definition import WorkflowDefinition  # noqa: E402
from models.workflow_run import WorkflowRun, StepRun  # noqa: E402


@pytest.fixture(scope="session", autouse=True)
async def prepare_database():
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.drop_all)
        await conn.run_sync(Base.metadata.create_all)

    yield

    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.drop_all)

    await engine.dispose()


@pytest.fixture(autouse=True)
async def clean_database():
    async with async_session_factory() as session:
        for model in [
            ApprovalRequest,
            AuditLog,
            StepRun,
            WorkflowRun,
            WorkflowDefinition,
            User,
        ]:
            await session.execute(delete(model))
        await session.commit()
    yield


@pytest.fixture
async def client() -> AsyncGenerator[AsyncClient, None]:
    transport = ASGITransport(app=app)
    async with AsyncClient(
        transport=transport,
        base_url="http://testserver",
    ) as ac:
        yield ac


@pytest.fixture
async def db_session() -> AsyncGenerator[AsyncSession, None]:
    async with async_session_factory() as session:
        yield session


@pytest.fixture
async def admin_user(db_session: AsyncSession) -> User:
    user = User(
        id=str(uuid4()),
        email=settings.seed_admin_email,
        full_name=settings.seed_admin_full_name,
        password_hash=hash_password(settings.seed_admin_password),
        role=UserRole.ADMIN,
        is_active=True,
        is_verified=True,
    )
    db_session.add(user)
    await db_session.commit()
    await db_session.refresh(user)
    return user


@pytest.fixture
async def auth_headers(admin_user: User):
    token = create_access_token(
        str(admin_user.id),
        admin_user.email,
        str(admin_user.role),
    )
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture
async def sample_definition(db_session: AsyncSession, admin_user: User) -> WorkflowDefinition:
    result = WorkflowDefinition(
        id=str(uuid4()),
        name="Test Approval Flow",
        slug=f"test-approval-flow-{uuid4().hex[:8]}",
        description="Test flow for API coverage",
        version=1,
        is_active=True,
        created_by=admin_user.id,
        definition={
            "entry_point": "approve_step",
            "steps": [
                {
                    "id": "approve_step",
                    "type": "APPROVAL",
                    "name": "Manager approval",
                    "config": {"message": "Approve this request"},
                    "on_approve": "end_step",
                    "on_reject": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "end_step",
                    "type": "TRANSFORM",
                    "name": "Finish flow",
                    "config": {"result": "done"},
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
            ],
        },
        tags=["test"],
    )
    db_session.add(result)
    await db_session.commit()
    await db_session.refresh(result)
    return result


@pytest.fixture
async def sample_run(
    db_session: AsyncSession,
    admin_user: User,
    sample_definition: WorkflowDefinition,
) -> WorkflowRun:
    run = WorkflowRun(
        id=str(uuid4()),
        definition_id=sample_definition.id,
        status=WorkflowStatus.WAITING_APPROVAL.value,
        triggered_by=admin_user.id,
        context={"request_id": "REQ-T-001", "source": "pytest", "requested_by": admin_user.email},
        current_step_id="approve_step",
        status_message="Waiting for approval",
    )
    db_session.add(run)
    await db_session.commit()
    await db_session.refresh(run)
    return run


@pytest.fixture
async def sample_step_run(db_session: AsyncSession, sample_run: WorkflowRun) -> StepRun:
    step_run = StepRun(
        id=str(uuid4()),
        run_id=sample_run.id,
        step_id="approve_step",
        step_name="Manager approval",
        step_type="APPROVAL",
        status="RUNNING",
        attempt_number=1,
        max_attempts=1,
        input_data={"request_id": "REQ-T-001"},
        output_data=None,
        error_message=None,
    )
    db_session.add(step_run)
    await db_session.commit()
    await db_session.refresh(step_run)
    return step_run


@pytest.fixture
async def sample_approval(
    db_session: AsyncSession,
    sample_run: WorkflowRun,
    sample_step_run: StepRun,
) -> ApprovalRequest:
    approval = ApprovalRequest(
        id=str(uuid4()),
        run_id=sample_run.id,
        step_run_id=sample_step_run.id,
        status=ApprovalStatus.PENDING.value,
        required_role=UserRole.APPROVER.value,
        prompt_message="Approve this request",
        context_snapshot={"request_id": "REQ-T-001"},
        expires_at=datetime.now(timezone.utc) + timedelta(days=1),
    )
    db_session.add(approval)
    await db_session.commit()
    await db_session.refresh(approval)
    return approval


@pytest.fixture
async def sample_audit(
    db_session: AsyncSession,
    admin_user: User,
    sample_run: WorkflowRun,
) -> AuditLog:
    audit = AuditLog(
        id=str(uuid4()),
        action="APPROVAL_REQUESTED",
        entity_type="approval_request",
        entity_id=str(uuid4()),
        actor_id=admin_user.id,
        actor_email=admin_user.email,
        before_state=None,
        after_state={"status": "PENDING"},
        metadata_json={"source": "pytest"},
        run_id=sample_run.id,
    )
    db_session.add(audit)
    await db_session.commit()
    await db_session.refresh(audit)
    return audit


@pytest.fixture
def mock_arq_pool(monkeypatch):
    import routers.workflows as workflows_router

    class DummyRedis:
        async def enqueue_job(self, *args, **kwargs):
            return None

        async def close(self):
            return None

    async def fake_create_pool(*args, **kwargs):
        return DummyRedis()

    monkeypatch.setattr(workflows_router, "create_pool", fake_create_pool)
