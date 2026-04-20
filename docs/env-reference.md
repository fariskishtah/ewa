# Environment Reference

## Core app
- `ENVIRONMENT`
  - values: `development`, `production`
- `DEBUG`
  - values: `true`, `false`
- `SECRET_KEY`
  - required in all environments
  - used for JWT signing

## Database
- `POSTGRES_DB`
- `POSTGRES_USER`
- `POSTGRES_PASSWORD`
- `DATABASE_URL`
  - async SQLAlchemy URL
  - production example:
    - `postgresql+asyncpg://ewa:password@postgres:5432/ewa`

## Redis
- `REDIS_URL`
  - example:
    - `redis://redis:6379/0`

## CORS / frontend
- `CORS_ORIGINS`
  - comma-separated origins
- `NEXT_PUBLIC_API_URL`
  - frontend API base URL
  - production behind nginx example:
    - `http://localhost/api`

## Integrations
- `USE_MOCK_INTEGRATIONS`
  - `true` in local demo
  - `false` in real integrations mode

## Slack
- `SLACK_BOT_TOKEN`
- `SLACK_DEFAULT_CHANNEL`

## Jira
- `JIRA_BASE_URL`
- `JIRA_EMAIL`
- `JIRA_API_TOKEN`
- `JIRA_PROJECT_KEY`

## Email
- `SMTP_HOST`
- `SMTP_PORT`
- `SMTP_USERNAME`
- `SMTP_PASSWORD`
- `SMTP_FROM`

## Prometheus
- `PROMETHEUS_MULTIPROC_DIR`
  - shared writable path for api + worker
