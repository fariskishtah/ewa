# Demo Walkthrough

## Goal
Show the platform as an enterprise workflow orchestration system with:
- durable execution
- approval gates
- auditability
- admin operations UI

## Demo credentials
- Email: admin@example.com
- Password: Admin1234!

## Demo order

### 1. Login
Open:
- /login

Sign in as admin.

### 2. Dashboard
Open:
- /dashboard

Show:
- active definitions
- pending approvals
- run status distribution
- recent runs
- recent approvals

### 3. Definitions
Open:
- /definitions

Show:
- available workflow templates
- active/inactive state
- clone action
- trigger action

### 4. Definition details
Open any definition.

Show:
- metadata
- DAG viewer
- recent runs for this definition
- raw JSON definition

### 5. Trigger a workflow
Open:
- /trigger

Use:
- preset context
- selected definition
- trigger workflow

### 6. Approval flow
Open:
- /approvals

Approve or reject a pending request.

### 7. Runs
Open:
- /runs

Show:
- filters
- run status
- operator actions
- run details timeline

### 8. Audit
Open:
- /audit

Show:
- immutable audit events
- run correlation
- detail page

### 9. Admin users
Open:
- /admin/users

Show:
- search
- pagination
- role change
- activate/deactivate
- details page
- reset password flow

### 10. Export
Show JSON/CSV export from:
- definitions
- runs
- audit
- users

### 11. Metrics / health
Show:
- /metrics
- /health
- /health/live
- /health/ready
- /health/deep

## Suggested demo story
1. Admin logs in
2. Reviews workflow definitions
3. Triggers a workflow
4. Approval request is created
5. Approver/admin decides
6. Workflow continues
7. Run timeline updates
8. Audit log records everything
9. Admin manages users
10. Ops checks health and metrics

## Demo checklist
- login works
- dashboard loads
- definitions exist
- trigger works
- approvals work
- runs load
- audit loads
- admin users load
- exports work
