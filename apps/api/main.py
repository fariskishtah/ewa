from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from prometheus_client import CONTENT_TYPE_LATEST, CollectorRegistry, generate_latest, multiprocess
from starlette.responses import Response
from slowapi.errors import RateLimitExceeded
from slowapi.middleware import SlowAPIMiddleware
from slowapi import _rate_limit_exceeded_handler
from redis.asyncio import Redis

from config import settings
from database import check_database_health
from middleware.rate_limit import limiter
from routers.auth import router as auth_router
from routers.workflows import router as workflows_router
from routers.approvals import router as approvals_router
from routers.audit import router as audit_router
from routers.dashboard import router as dashboard_router
from routers.operator import router as operator_router
from routers.users import router as users_router

app = FastAPI(
    title="Enterprise Workflow Agent API",
    version="1.0.0",
    description="Durable workflow orchestration with approvals, audit logs, metrics, and operator controls.",
)

app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)
app.add_middleware(SlowAPIMiddleware)

origins = [x.strip() for x in settings.cors_origins.split(",") if x.strip()]

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins if origins else ["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_router)
app.include_router(workflows_router)
app.include_router(approvals_router)
app.include_router(audit_router)
app.include_router(dashboard_router)
app.include_router(operator_router)
app.include_router(users_router)


@app.get("/health", summary="Basic liveness check")
async def health():
    return {
        "status": "ok",
        "environment": settings.environment,
        "service": "ewa-api",
    }


@app.get("/health/live", summary="Kubernetes-style liveness probe")
async def health_live():
    return {"status": "alive"}


@app.get("/health/ready", summary="Kubernetes-style readiness probe")
async def health_ready():
    db_ok = await check_database_health()

    redis_ok = False
    try:
        redis = Redis.from_url(settings.redis_url, decode_responses=True)
        pong = await redis.ping()
        redis_ok = bool(pong)
        await redis.close()
    except Exception:
        redis_ok = False

    ready = db_ok and redis_ok

    return {
        "status": "ready" if ready else "not_ready",
        "checks": {
            "database": db_ok,
            "redis": redis_ok,
        },
    }


@app.get("/health/deep", summary="Deep health check with dependency details")
async def health_deep():
    db_ok = await check_database_health()

    redis_ok = False
    redis_error = None
    try:
        redis = Redis.from_url(settings.redis_url, decode_responses=True)
        pong = await redis.ping()
        redis_ok = bool(pong)
        await redis.close()
    except Exception as exc:
        redis_error = str(exc)

    return {
        "status": "ok" if db_ok and redis_ok else "degraded",
        "environment": settings.environment,
        "service": "ewa-api",
        "checks": {
            "database": db_ok,
            "redis": redis_ok,
        },
        "pool": {
            "size": settings.database_pool_size,
            "max_overflow": settings.database_max_overflow,
            "timeout": settings.database_pool_timeout,
            "recycle": settings.database_pool_recycle,
        },
        "mock_integrations": settings.use_mock_integrations,
        "errors": {
            "redis": redis_error,
        },
    }


@app.get("/metrics", summary="Prometheus metrics")
async def metrics():
    registry = CollectorRegistry()
    multiprocess.MultiProcessCollector(registry)
    data = generate_latest(registry)
    return Response(content=data, media_type=CONTENT_TYPE_LATEST)
