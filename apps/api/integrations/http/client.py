from typing import Protocol, Any, Optional

import httpx

from config import settings


class HttpClientProtocol(Protocol):
    async def call(
        self,
        *,
        method: str,
        url: str,
        headers: Optional[dict[str, Any]] = None,
        json_body: Any = None,
    ) -> dict[str, Any]:
        ...


class MockHttpClient:
    async def call(
        self,
        *,
        method: str,
        url: str,
        headers: Optional[dict[str, Any]] = None,
        json_body: Any = None,
    ) -> dict[str, Any]:
        return {
            "provider": "mock_http",
            "method": method,
            "url": url,
            "headers": headers or {},
            "payload": json_body,
            "status_code": 200,
            "response": {"ok": True},
            "executed": True,
        }


class RealHttpClient:
    async def call(
        self,
        *,
        method: str,
        url: str,
        headers: Optional[dict[str, Any]] = None,
        json_body: Any = None,
    ) -> dict[str, Any]:
        async with httpx.AsyncClient(timeout=20.0) as client:
            response = await client.request(
                method=method,
                url=url,
                headers=headers or {},
                json=json_body,
            )

        content_type = response.headers.get("content-type", "")
        parsed_body: Any
        if "application/json" in content_type:
            try:
                parsed_body = response.json()
            except Exception:
                parsed_body = response.text
        else:
            parsed_body = response.text

        return {
            "provider": "http",
            "method": method,
            "url": url,
            "headers": headers or {},
            "payload": json_body,
            "status_code": response.status_code,
            "response": parsed_body,
            "executed": response.is_success,
        }


def get_http_client() -> HttpClientProtocol:
    if settings.use_mock_integrations:
        return MockHttpClient()
    return RealHttpClient()
