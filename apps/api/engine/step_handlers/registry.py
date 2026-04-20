from abc import ABC, abstractmethod
from typing import Any


class BaseStepHandler(ABC):
    step_type: str = ""

    @abstractmethod
    async def execute(
        self,
        *,
        db,
        run,
        step_run,
        step_definition: dict[str, Any],
        context: dict[str, Any],
    ) -> dict[str, Any]:
        raise NotImplementedError


_HANDLER_REGISTRY: dict[str, BaseStepHandler] = {}


def register_handler(handler: BaseStepHandler) -> None:
    if not handler.step_type:
        raise ValueError("Handler must define step_type")
    _HANDLER_REGISTRY[handler.step_type] = handler


def get_handler(step_type: str) -> BaseStepHandler:
    handler = _HANDLER_REGISTRY.get(step_type)
    if not handler:
        raise KeyError(f"No handler registered for step type: {step_type}")
    return handler


def list_handlers() -> list[str]:
    return sorted(_HANDLER_REGISTRY.keys())
