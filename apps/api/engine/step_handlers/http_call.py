from typing import Any

from engine.context import resolve_templates
from engine.step_handlers.registry import BaseStepHandler
from integrations.http.client import get_http_client
from models.base import StepRunStatus


class HttpCallStepHandler(BaseStepHandler):
    step_type = "HTTP_CALL"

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

        method = str(config.get("method", "GET")).upper()
        url = config.get("url", "")
        headers = config.get("headers", {})
        payload = config.get("json", config.get("body"))

        client = get_http_client()
        result = await client.call(
            method=method,
            url=url,
            headers=headers,
            json_body=payload,
        )

        step_run.status = StepRunStatus.COMPLETED.value
        step_run.output_data = result

        await db.flush()
        return result


class ConditionStepHandler(BaseStepHandler):
    step_type = "CONDITION"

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

        field = config.get("field")
        expected = config.get("equals")
        actual = context.get(field) if field else None
        matched = actual == expected

        result = {
            "field": field,
            "actual": actual,
            "expected": expected,
            "matched": matched,
        }

        step_run.status = StepRunStatus.COMPLETED.value
        step_run.output_data = result

        await db.flush()
        return result


class WaitStepHandler(BaseStepHandler):
    step_type = "WAIT"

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

        seconds = int(config.get("seconds", 0))

        result = {
            "wait_seconds": seconds,
            "deferred": True,
        }

        step_run.status = StepRunStatus.COMPLETED.value
        step_run.output_data = result

        await db.flush()
        return result


class TransformStepHandler(BaseStepHandler):
    step_type = "TRANSFORM"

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

        result = {
            "transformed": True,
            "data": config,
        }

        if isinstance(config, dict):
            run.context = {**run.context, **config}

        step_run.status = StepRunStatus.COMPLETED.value
        step_run.output_data = result

        await db.flush()
        return result


class FailTestStepHandler(BaseStepHandler):
    step_type = "FAIL_TEST"

    async def execute(
        self,
        *,
        db,
        run,
        step_run,
        step_definition: dict[str, Any],
        context: dict[str, Any],
    ) -> dict[str, Any]:
        raise RuntimeError("Intentional failure for retry/on_failure test")
