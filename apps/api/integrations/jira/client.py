from typing import Protocol, Any
import base64

import httpx

from config import settings


class JiraClientProtocol(Protocol):
    async def create_ticket(
        self,
        *,
        project_key: str,
        summary: str,
        description: str,
        issue_type: str,
    ) -> dict[str, Any]:
        ...


class MockJiraClient:
    async def create_ticket(
        self,
        *,
        project_key: str,
        summary: str,
        description: str,
        issue_type: str,
    ) -> dict[str, Any]:
        import uuid

        ticket_key = f"{project_key}-{str(uuid.uuid4())[:8].upper()}"
        return {
            "provider": "mock_jira",
            "ticket_key": ticket_key,
            "project_key": project_key,
            "summary": summary,
            "description": description,
            "issue_type": issue_type,
            "created": True,
        }


class RealJiraClient:
    def __init__(self, base_url: str, email: str, api_token: str):
        self.base_url = base_url.rstrip("/")
        self.email = email
        self.api_token = api_token

    async def create_ticket(
        self,
        *,
        project_key: str,
        summary: str,
        description: str,
        issue_type: str,
    ) -> dict[str, Any]:
        if not self.base_url or not self.email or not self.api_token:
            raise ValueError("Jira credentials are incomplete")

        creds = f"{self.email}:{self.api_token}".encode("utf-8")
        auth_header = base64.b64encode(creds).decode("utf-8")

        headers = {
            "Authorization": f"Basic {auth_header}",
            "Accept": "application/json",
            "Content-Type": "application/json",
        }

        payload = {
            "fields": {
                "project": {"key": project_key},
                "summary": summary,
                "description": description,
                "issuetype": {"name": issue_type},
            }
        }

        async with httpx.AsyncClient(timeout=20.0) as client:
            response = await client.post(
                f"{self.base_url}/rest/api/3/issue",
                headers=headers,
                json=payload,
            )
            response.raise_for_status()
            data = response.json()

        return {
            "provider": "jira",
            "ticket_key": data.get("key"),
            "ticket_id": data.get("id"),
            "project_key": project_key,
            "summary": summary,
            "description": description,
            "issue_type": issue_type,
            "created": True,
            "raw": data,
        }


def get_jira_client() -> JiraClientProtocol:
    if settings.use_mock_integrations:
        return MockJiraClient()
    return RealJiraClient(
        settings.jira_base_url,
        settings.jira_email,
        settings.jira_api_token,
    )
