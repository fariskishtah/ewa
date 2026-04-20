import pytest


@pytest.mark.asyncio
async def test_list_approvals(client, auth_headers, sample_approval):
    response = await client.get("/approvals?page=1&page_size=5", headers=auth_headers)
    assert response.status_code == 200, response.text

    data = response.json()
    assert "items" in data
    assert data["total"] >= 1


@pytest.mark.asyncio
async def test_get_approval_detail(client, auth_headers, sample_approval):
    response = await client.get(f"/approvals/{sample_approval.id}", headers=auth_headers)
    assert response.status_code == 200, response.text

    data = response.json()
    assert data["id"] == sample_approval.id
    assert data["status"] == "PENDING"
