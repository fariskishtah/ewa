# Enterprise Workflow Agent (EWA)

Enterprise workflow orchestration platform with:
- FastAPI backend
- PostgreSQL persistent state
- Redis + ARQ durable execution
- approval gates
- audit logs
- Prometheus metrics
- Next.js admin UI
- mock/real integration factories

## Core value
EWA lets operators and admins trigger named workflows that execute as DAG-based step chains, pause for human approval when required, resume automatically, and keep a full audit trail of state changes.

## Main capabilities
- durable workflow execution
- human-in-the-loop approvals
- JWT auth + RBAC
- auditability
- observability
- admin operations UI
- demo-ready seeded flows

## Architecture
See:
- `docs/architecture/architecture-diagram.md`

## Stack
- FastAPI
- SQLAlchemy async
- PostgreSQL
- Redis
- ARQ
- Prometheus client
- Next.js
- TypeScript
- Nginx
- Docker Compose

## Local quick start

### Start stack
```bash
make up
