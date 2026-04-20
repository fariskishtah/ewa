import pytest


@pytest.mark.asyncio
async def test_dashboard_summary_returns_expected_keys(client, auth_headers):
    response = await client.get("/dashboard/summary", headers=auth_headers)
    assert response.status_code == 200, response.text

    data = response.json()
    assert "users_total" in data
    assert "definitions_total" in data
    assert "runs_total" in data
    assert "workflow_runs_by_status" in data
    assert "recent_runs" in data
    assert "recent_approvals" in data
