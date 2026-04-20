import pytest


@pytest.mark.asyncio
async def test_list_audit_logs(client, auth_headers, sample_audit):
    response = await client.get("/audit/logs?page=1&page_size=5", headers=auth_headers)
    assert response.status_code == 200, response.text

    data = response.json()
    assert "items" in data
    assert data["total"] >= 1


@pytest.mark.asyncio
async def test_get_audit_log_detail(client, auth_headers, sample_audit):
    response = await client.get(f"/audit/logs/{sample_audit.id}", headers=auth_headers)
    assert response.status_code == 200, response.text

    data = response.json()
    assert data["id"] == sample_audit.id
    assert data["action"] == "APPROVAL_REQUESTED"
