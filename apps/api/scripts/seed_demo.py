import asyncio

from sqlalchemy import select

from database import async_session_factory
from models.workflow_definition import WorkflowDefinition


DEMO_DEFINITIONS = [
    {
        "name": "Simple approval flow",
        "slug": "simple-approval-flow",
        "description": "Approval -> Slack -> Transform",
        "tags": ["demo", "approval", "slack"],
        "definition": {
            "entry_point": "approve_step",
            "steps": [
                {
                    "id": "approve_step",
                    "type": "APPROVAL",
                    "name": "Manager approval",
                    "config": {"message": "Approve this request"},
                    "on_approve": "notify_step",
                    "on_reject": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "notify_step",
                    "type": "SLACK_MESSAGE",
                    "name": "Notify channel",
                    "config": {
                        "channel": "ops-alerts",
                        "message": "Approved and proceeding for {{context.request_id}}",
                    },
                    "on_success": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "end_step",
                    "type": "TRANSFORM",
                    "name": "Finish workflow",
                    "config": {"result": "done"},
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
            ],
        },
    },
    {
        "name": "Jira approval flow",
        "slug": "jira-approval-flow",
        "description": "Approval -> Jira -> Transform",
        "tags": ["demo", "approval", "jira"],
        "definition": {
            "entry_point": "approve_step",
            "steps": [
                {
                    "id": "approve_step",
                    "type": "APPROVAL",
                    "name": "Manager approval",
                    "config": {"message": "Approve Jira creation"},
                    "on_approve": "jira_step",
                    "on_reject": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "jira_step",
                    "type": "JIRA_TICKET",
                    "name": "Create Jira ticket",
                    "config": {
                        "project_key": "OPS",
                        "summary": "Incident {{context.request_id}}",
                        "description": "Triggered by {{context.requested_by}} from {{context.source}}",
                        "issue_type": "Task",
                    },
                    "on_success": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "end_step",
                    "type": "TRANSFORM",
                    "name": "Finish workflow",
                    "config": {"result": "jira_done"},
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
            ],
        },
    },
    {
        "name": "Email approval flow",
        "slug": "email-approval-flow",
        "description": "Approval -> Email -> Transform",
        "tags": ["demo", "approval", "email"],
        "definition": {
            "entry_point": "approve_step",
            "steps": [
                {
                    "id": "approve_step",
                    "type": "APPROVAL",
                    "name": "Manager approval",
                    "config": {"message": "Approve Email sending"},
                    "on_approve": "email_step",
                    "on_reject": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "email_step",
                    "type": "EMAIL",
                    "name": "Send email",
                    "config": {
                        "to": "{{context.requested_by}}",
                        "subject": "Workflow {{context.request_id}} approved",
                        "body": "Hello, your workflow {{context.request_id}} was approved from {{context.source}}.",
                    },
                    "on_success": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "end_step",
                    "type": "TRANSFORM",
                    "name": "Finish workflow",
                    "config": {"result": "email_done"},
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
            ],
        },
    },
    {
        "name": "HTTP approval flow",
        "slug": "http-approval-flow",
        "description": "Approval -> HTTP -> Transform",
        "tags": ["demo", "approval", "http"],
        "definition": {
            "entry_point": "approve_step",
            "steps": [
                {
                    "id": "approve_step",
                    "type": "APPROVAL",
                    "name": "Manager approval",
                    "config": {"message": "Approve HTTP call"},
                    "on_approve": "http_step",
                    "on_reject": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "http_step",
                    "type": "HTTP_CALL",
                    "name": "Call webhook",
                    "config": {
                        "method": "POST",
                        "url": "https://example.com/webhook/{{context.request_id}}",
                        "headers": {"X-Workflow-Source": "{{context.source}}"},
                        "json": {
                            "request_id": "{{context.request_id}}",
                            "requested_by": "{{context.requested_by}}",
                        },
                    },
                    "on_success": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "end_step",
                    "type": "TRANSFORM",
                    "name": "Finish workflow",
                    "config": {"result": "http_done"},
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
            ],
        },
    },
    {
        "name": "Failure retry flow",
        "slug": "failure-retry-flow",
        "description": "Intentional failure -> retry -> on_failure recovery",
        "tags": ["demo", "failure", "retry"],
        "definition": {
            "entry_point": "fail_step",
            "steps": [
                {
                    "id": "fail_step",
                    "type": "FAIL_TEST",
                    "name": "Intentional failure",
                    "config": {},
                    "on_failure": "recovery_step",
                    "retry": {"max_attempts": 2, "backoff_seconds": 0},
                },
                {
                    "id": "recovery_step",
                    "type": "TRANSFORM",
                    "name": "Recovery transform",
                    "config": {"result": "recovered_after_failure"},
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
            ],
        },
    },
]


async def seed_demo():
    async with async_session_factory() as session:
        created = 0
        skipped = 0

        for item in DEMO_DEFINITIONS:
            existing = await session.execute(
                select(WorkflowDefinition).where(WorkflowDefinition.slug == item["slug"])
            )
            if existing.scalar_one_or_none():
                skipped += 1
                continue

            session.add(
                WorkflowDefinition(
                    name=item["name"],
                    slug=item["slug"],
                    description=item["description"],
                    version=1,
                    is_active=True,
                    created_by=None,
                    definition=item["definition"],
                    tags=item["tags"],
                )
            )
            created += 1

        await session.commit()
        print({"created": created, "skipped": skipped, "total": len(DEMO_DEFINITIONS)})


if __name__ == "__main__":
    asyncio.run(seed_demo())
