from typing import Any

from engine.context import resolve_templates
from engine.step_handlers.registry import BaseStepHandler
from integrations.jira.client import get_jira_client
from models.base import StepRunStatus


class JiraTicketStepHandler(BaseStepHandler):
    step_type = "JIRA_TICKET"

    async def execute(
        self,
        *,
        db,
        run,
        step_run,
        step_definition: dict[str, Any],
        context: dict[str, Any],
    ) -> dict[str, Any]:
        config = resolve_templates(step_definition.get("config", {}) or {}, context)

        project_key = config.get("project_key", "OPS")
        summary = config.get("summary", "Auto-created ticket")
        description = config.get("description", "")
        issue_type = config.get("issue_type", "Task")

        client = get_jira_client()
        result = await client.create_ticket(
            project_key=project_key,
            summary=summary,
            description=description,
            issue_type=issue_type,
        )

        step_run.status = StepRunStatus.COMPLETED.value
        step_run.output_data = result

        await db.flush()
        return result
