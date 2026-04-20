from typing import Any

from engine.context import resolve_templates
from engine.step_handlers.registry import BaseStepHandler
from integrations.email.client import get_email_client
from models.base import StepRunStatus


class EmailStepHandler(BaseStepHandler):
    step_type = "EMAIL"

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

        to = config.get("to", "")
        subject = config.get("subject", "Workflow email")
        body = config.get("body", "")
        cc = config.get("cc")
        bcc = config.get("bcc")

        client = get_email_client()
        result = await client.send_email(
            to=to,
            subject=subject,
            body=body,
            cc=cc,
            bcc=bcc,
        )

        step_run.status = StepRunStatus.COMPLETED.value
        step_run.output_data = result

        await db.flush()
        return result
