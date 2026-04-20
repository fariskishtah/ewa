import asyncio
from sqlalchemy import select

from database import async_session_factory
from models.user import User
from models.workflow_definition import WorkflowDefinition


DEFINITIONS = [
    {
        "name": "Incident Response Flow",
        "slug": "incident-response-flow",
        "description": "Critical incident approval then notify then finish",
        "tags": ["demo", "incident", "ops"],
        "definition": {
            "entry_point": "approve_step",
            "steps": [
                {
                    "id": "approve_step",
                    "type": "APPROVAL",
                    "name": "Manager approval",
                    "config": {"message": "Approve incident escalation"},
                    "on_approve": "notify_step",
                    "on_reject": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "notify_step",
                    "type": "SLACK_MESSAGE",
                    "name": "Notify ops channel",
                    "config": {"channel": "ops-alerts", "message": "Incident approved"},
                    "on_success": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "end_step",
                    "type": "TRANSFORM",
                    "name": "Finish flow",
                    "config": {"result": "incident_done"},
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
            ],
        },
    },
    {
        "name": "Finance Release Flow",
        "slug": "finance-release-flow",
        "description": "Finance approval then email then finish",
        "tags": ["demo", "finance"],
        "definition": {
            "entry_point": "approve_step",
            "steps": [
                {
                    "id": "approve_step",
                    "type": "APPROVAL",
                    "name": "Finance approval",
                    "config": {"message": "Approve finance release"},
                    "on_approve": "email_step",
                    "on_reject": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "email_step",
                    "type": "EMAIL",
                    "name": "Send finance email",
                    "config": {
                        "to": "finance@example.com",
                        "subject": "Finance release approved",
                        "body": "Finance request approved and ready.",
                    },
                    "on_success": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "end_step",
                    "type": "TRANSFORM",
                    "name": "Finish flow",
                    "config": {"result": "finance_done"},
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
            ],
        },
    },
    {
        "name": "Infra Deploy Flow",
        "slug": "infra-deploy-flow",
        "description": "Approval then jira then http callback",
        "tags": ["demo", "infra", "deploy"],
        "definition": {
            "entry_point": "approve_step",
            "steps": [
                {
                    "id": "approve_step",
                    "type": "APPROVAL",
                    "name": "Deploy approval",
                    "config": {"message": "Approve infra deployment"},
                    "on_approve": "jira_step",
                    "on_reject": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "jira_step",
                    "type": "JIRA_TICKET",
                    "name": "Create deploy ticket",
                    "config": {
                        "project_key": "OPS",
                        "summary": "Deployment request",
                        "description": "Deployment approved",
                        "issue_type": "Task",
                    },
                    "on_success": "http_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "http_step",
                    "type": "HTTP_CALL",
                    "name": "Call deploy hook",
                    "config": {
                        "url": "https://example.com/deploy",
                        "method": "POST",
                    },
                    "on_success": "end_step",
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
                {
                    "id": "end_step",
                    "type": "TRANSFORM",
                    "name": "Finish flow",
                    "config": {"result": "deploy_done"},
                    "retry": {"max_attempts": 1, "backoff_seconds": 0},
                },
            ],
        },
    },
]


async def main():
    async with async_session_factory() as db:
        admin = (
            await db.execute(select(User).where(User.email == "admin@example.com"))
        ).scalar_one_or_none()

        if not admin:
            print("admin@example.com not found. Seed admin first.")
            return

        created = 0
        skipped = 0

        for item in DEFINITIONS:
            existing = (
                await db.execute(
                    select(WorkflowDefinition).where(WorkflowDefinition.slug == item["slug"])
                )
            ).scalar_one_or_none()

            if existing:
                skipped += 1
                continue

            definition = WorkflowDefinition(
                name=item["name"],
                slug=item["slug"],
                description=item["description"],
                version=1,
                is_active=True,
                created_by=admin.id,
                definition=item["definition"],
                tags=item["tags"],
            )
            db.add(definition)
            created += 1

        await db.commit()
        print(f"seed_demo complete: created={created}, skipped={skipped}")


if __name__ == "__main__":
    asyncio.run(main())
