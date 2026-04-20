# Enterprise Workflow Agent (EWA)

Production-minded autonomous workflow orchestration system with:
- FastAPI backend
- PostgreSQL state storage
- Redis + ARQ durable workers
- JWT auth + RBAC
- Human approval gates
- Append-only audit logs
- Prometheus metrics
- Mock/real integration factories
- Minimal admin UI in Next.js

## Core capabilities

### Durable execution
Workflow runs are stored in PostgreSQL and executed by ARQ workers through Redis-backed job queues. Runs can be resumed, retried, and cancelled.

### Human-in-the-loop
Approval steps pause execution and create approval requests. Approvers can approve or reject, and the workflow continues along the configured path.

### RBAC
System roles:
- ADMIN
- OPERATOR
- APPROVER
- VIEWER

### Auditability
Every major transition is written to audit logs:
- workflow completion/failure/cancellation
- step started/completed/failed/retried
- approval requested/decided

### Observability
Prometheus metrics include:
- workflow trigger totals
- workflow completion totals
- step execution totals
- approval decisions
- workflow durations
- step durations

### Real integrations, zero rewrite
Factories exist for:
- Slack
- Jira
- Email
- HTTP

Mock mode is enabled by default. Real mode is enabled by switching environment values.

## Stack

- FastAPI
- SQLAlchemy async
- PostgreSQL
- Alembic
- Redis
- ARQ
- Prometheus client
- Next.js
- TypeScript

## Project structure

ewa/
├── apps/
│   ├── api/
│   └── web/
├── docker-compose.yml
├── Makefile
├── README.md
└── DEPLOYMENT.md

## Quick start

Start services:

make up

Seed admin user:

make seed-admin

Seed demo workflow definitions:

make seed-demo

Show dashboard summary:

make summary

Show metrics:

make metrics

## Admin login

- Email: admin@example.com
- Password: Admin1234!

## UI routes

- /login
- /dashboard
- /definitions
- /definitions/new
- /definitions/[id]
- /trigger
- /approvals
- /runs
- /runs/[id]
- /audit
- /audit/[id]

## Demo workflow definitions

- simple-approval-flow
- jira-approval-flow
- email-approval-flow
- http-approval-flow
- failure-retry-flow

## Main API areas

### Auth
- POST /auth/login
- GET /auth/me

### Dashboard
- GET /dashboard/summary

### Workflow definitions
- GET /workflows/definitions
- POST /workflows/definitions
- GET /workflows/definitions/{id}
- POST /workflows/definitions/{id}/trigger

### Workflow runs
- GET /workflows/runs
- GET /workflows/runs/{id}

### Approvals
- GET /approvals
- GET /approvals/{id}
- POST /approvals/{id}/decision

### Audit
- GET /audit/logs
- GET /audit/logs/{id}

### Operator controls
- GET /operator/runs/{id}
- POST /operator/runs/{id}/resume
- POST /operator/runs/{id}/retry
- POST /operator/runs/{id}/cancel

### Metrics
- GET /metrics

## Demo flow

1. Login
2. Open dashboard
3. Review definitions
4. Trigger a workflow from UI
5. Approve or reject from approvals page
6. Inspect run detail page
7. Inspect audit logs
8. Inspect metrics

## Deployment

See:
- DEPLOYMENT.md

## Notes

- Integrations default to mock mode
- Prometheus multiprocess mode is enabled for api + worker
- Approval decisions resume workflows through ARQ
- Failure/retry behavior supports on_failure transitions
