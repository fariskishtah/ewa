# Architecture Diagram

```text
┌───────────────────────────────────────────────┐
│                 Admin / Operator UI           │
│                    Next.js Web                │
└──────────────────────────┬────────────────────┘
                           │
                           ▼
┌───────────────────────────────────────────────┐
│                  FastAPI API                  │
│ auth / workflows / approvals / audit / users │
└───────────────┬─────────────────────┬─────────┘
                │                     │
                ▼                     ▼
      ┌──────────────────┐   ┌──────────────────┐
      │    PostgreSQL    │   │      Redis       │
      │ source of truth  │   │ queue + runtime  │
      └──────────────────┘   └─────────┬────────┘
                                        │
                                        ▼
                           ┌────────────────────────┐
                           │      ARQ Worker        │
                           │ execute / resume jobs  │
                           └────────────┬───────────┘
                                        │
                                        ▼
                     ┌────────────────────────────────────┐
                     │           Step Handlers            │
                     │ approval / slack / jira / email   │
                     │ http / transform                  │
                     └────────────────────────────────────┘

Cross-cutting concerns:
- JWT auth
- RBAC
- audit logs
- Prometheus metrics
- rate limiting
- health/readiness/liveness
- mock/real integration factory model
