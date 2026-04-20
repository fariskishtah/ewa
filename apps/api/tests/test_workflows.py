import pytest


@pytest.mark.asyncio
async def test_list_workflow_definitions(client, auth_headers, sample_definition):
    response = await client.get("/workflows/definitions", headers=auth_headers)
    assert response.status_code == 200, response.text

    items = response.json()
    assert isinstance(items, list)
    assert len(items) >= 1


@pytest.mark.asyncio
async def test_trigger_workflow_creates_run(client, auth_headers, sample_definition, mock_arq_pool):
    response = await client.post(
        f"/workflows/definitions/{sample_definition.id}/trigger",
        headers=auth_headers,
        json={
            "context": {
                "request_id": "REQ-TRIGGER-001",
                "source": "pytest",
                "requested_by": "admin@example.com",
            }
        },
    )
    assert response.status_code == 201, response.text

    data = response.json()
    assert data["definition_id"] == sample_definition.id
    assert data["status"] == "PENDING"
    assert data["current_step_id"] == "approve_step"


@pytest.mark.asyncio
async def test_list_workflow_runs(client, auth_headers, sample_run):
    response = await client.get("/workflows/runs?page=1&page_size=5", headers=auth_headers)
    assert response.status_code == 200, response.text

    data = response.json()
    assert "items" in data
    assert "total" in data
    assert data["total"] >= 1
