from typing import Any

from engine.context import resolve_templates
from engine.step_handlers.registry import BaseStepHandler
from integrations.slack.client import get_slack_client
from models.base import StepRunStatus


class SlackMessageStepHandler(BaseStepHandler):
    step_type = "SLACK_MESSAGE"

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

        channel = config.get("channel", "general")
        message = config.get("message", "")

        client = get_slack_client()
        result = await client.send_message(channel=channel, text=message)

        step_run.status = StepRunStatus.COMPLETED.value
        step_run.output_data = result

        await db.flush()
        return result
