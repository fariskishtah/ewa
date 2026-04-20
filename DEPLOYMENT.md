# EWA Deployment Guide

## Overview

EWA consists of:
- FastAPI API service
- PostgreSQL database
- Redis broker
- ARQ worker
- Next.js admin UI

Recommended production topology:
- api
- worker
- postgres
- redis
- web
- reverse proxy (Nginx / Caddy / Traefik)

## Production checklist

### Security
- Change JWT secret key
- Use strong database password
- Restrict Redis access to private network only
- Serve API and web over HTTPS
- Configure real CORS origins
- Disable debug mode
- Store secrets in environment or secret manager
- Use real admin credentials, not demo credentials

### Database
- Run PostgreSQL with persistent volume
- Run migrations before starting production traffic
- Back up database regularly
- Monitor storage usage
- Set retention policy for audit logs if needed

### Redis / Workers
- Keep Redis internal only
- Start worker service separately from API
- Confirm resume/retry/cancel queue flow is operational
- Monitor worker restarts and queue backlog

### Metrics
- Expose /metrics internally
- Scrape with Prometheus
- Add dashboards in Grafana if needed

### Integrations
By default, integrations are mocked.
To enable real integrations:
- set USE_MOCK_INTEGRATIONS=false
- configure Slack credentials
- configure Jira credentials
- configure Email provider credentials
- configure external HTTP endpoints

## Required environment variables

### API
- DATABASE_URL
- REDIS_URL
- SECRET_KEY
- ENVIRONMENT=production
- DEBUG=false
- USE_MOCK_INTEGRATIONS=false
- CORS_ORIGINS=https://your-admin-domain.com
- PROMETHEUS_MULTIPROC_DIR=/tmp/prometheus

### Web
- NEXT_PUBLIC_API_URL=https://your-api-domain.com

## Suggested deployment flow

1. Build images
2. Start postgres and redis
3. Run migrations
4. Start api
5. Start worker
6. Start web
7. Verify /health
8. Verify /health/db
9. Verify /metrics
10. Verify login and trigger flow

## Post-deploy verification

- Can login from UI
- Can load dashboard
- Can create definition
- Can trigger workflow
- Can approve / reject
- Can inspect runs
- Can inspect audit logs
- Metrics visible on /metrics

## Notes

- Keep API and worker on the same code version
- Keep Prometheus multiprocess directory mounted for both api and worker
- Prefer managed PostgreSQL and managed Redis in serious production environments
