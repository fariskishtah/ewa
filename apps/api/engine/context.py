import re
from typing import Any


TEMPLATE_PATTERN = re.compile(r"\{\{\s*context\.([a-zA-Z0-9_\.\-]+)\s*\}\}")


def _get_from_path(data: dict[str, Any], path: str) -> Any:
    current: Any = data
    for part in path.split("."):
        if isinstance(current, dict) and part in current:
            current = current[part]
        else:
            return None
    return current


def resolve_template_string(template: str, context: dict[str, Any]) -> str:
    def replacer(match: re.Match[str]) -> str:
        path = match.group(1)
        value = _get_from_path(context, path)
        return "" if value is None else str(value)

    return TEMPLATE_PATTERN.sub(replacer, template)


def resolve_templates(value: Any, context: dict[str, Any]) -> Any:
    if isinstance(value, str):
        return resolve_template_string(value, context)

    if isinstance(value, dict):
        return {k: resolve_templates(v, context) for k, v in value.items()}

    if isinstance(value, list):
        return [resolve_templates(item, context) for item in value]

    return value
