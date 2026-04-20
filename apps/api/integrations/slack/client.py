from typing import Protocol, Any

import httpx

from config import settings


class SlackClientProtocol(Protocol):
    async def send_message(self, *, channel: str, text: str) -> dict[str, Any]:
        ...


class MockSlackClient:
    async def send_message(self, *, channel: str, text: str) -> dict[str, Any]:
        return {
            "provider": "mock_slack",
            "channel": channel,
            "message": text,
            "delivered": True,
        }


class RealSlackClient:
    def __init__(self, bot_token: str):
        self.bot_token = bot_token

    async def send_message(self, *, channel: str, text: str) -> dict[str, Any]:
        if not self.bot_token:
            raise ValueError("Slack bot token is missing")

        headers = {
            "Authorization": f"Bearer {self.bot_token}",
            "Content-Type": "application/json; charset=utf-8",
        }

        payload = {
            "channel": channel,
            "text": text,
        }

        async with httpx.AsyncClient(timeout=20.0) as client:
            response = await client.post(
                "https://slack.com/api/chat.postMessage",
                headers=headers,
                json=payload,
            )
            response.raise_for_status()
            data = response.json()

        if not data.get("ok"):
            raise RuntimeError(f"Slack API error: {data}")

        return {
            "provider": "slack",
            "channel": channel,
            "message": text,
            "delivered": True,
            "raw": data,
        }


def get_slack_client() -> SlackClientProtocol:
    if settings.use_mock_integrations:
        return MockSlackClient()
    return RealSlackClient(settings.slack_bot_token)
