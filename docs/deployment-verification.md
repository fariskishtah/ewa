# Deployment Verification Checklist

## 1. Services
Confirm containers are healthy:
- postgres
- redis
- api
- worker
- web
- nginx

## 2. Health endpoints
Check:
- `/health`
- `/health/live`
- `/health/ready`
- `/health/deep`

Expected:
- live => alive
- ready => ready
- deep => database=true and redis=true

## 3. Authentication
- Login with admin user
- Confirm `/auth/me` returns the authenticated profile

## 4. Dashboard
- Open dashboard
- Confirm summary cards load
- Confirm recent runs and recent approvals load

## 5. Definitions
- Open definitions page
- Confirm demo definitions exist
- Open one detail page
- Confirm DAG viewer loads

## 6. Trigger flow
- Trigger a workflow
- Confirm a new run appears
- Confirm approval request appears if applicable

## 7. Approvals
- Open approvals page
- Approve/reject a request
- Confirm run state changes

## 8. Runs
- Open runs list
- Open run detail timeline
- Confirm statuses and step outputs render

## 9. Audit
- Open audit page
- Confirm audit entries appear
- Open one audit detail page

## 10. Admin users
- Open admin users
- Create a test user
- Update role
- Toggle active/inactive

## 11. Metrics
- Verify `/metrics` is reachable from allowed network only

## 12. Backup readiness
- Confirm postgres volume exists
- Confirm redis appendonly data exists
- Confirm backup procedure documented
