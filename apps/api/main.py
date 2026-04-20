from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from prometheus_client import CONTENT_TYPE_LATEST, CollectorRegistry, generate_latest, multiprocess
from starlette.responses import Response
from slowapi.errors import RateLimitExceeded
from slowapi.middleware import SlowAPIMiddleware
from slowapi import _rate_limit_exceeded_handler

from config import settings
from middleware.rate_limit import limiter
from routers.auth import router as auth_router
from routers.workflows import router as workflows_router
from routers.approvals import router as approvals_router
from routers.audit import router as audit_router
from routers.dashboard import router as dashboard_router
from routers.operator import router as operator_router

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


@app.get("/health", summary="Basic health check")
async def health():
    return {"status": "ok", "environment": settings.environment}


@app.get("/metrics", summary="Prometheus metrics")
async def metrics():
    registry = CollectorRegistry()
    multiprocess.MultiProcessCollector(registry)
    data = generate_latest(registry)
    return Response(content=data, media_type=CONTENT_TYPE_LATEST)
