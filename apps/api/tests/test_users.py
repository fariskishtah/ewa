import pytest


@pytest.mark.asyncio
async def test_list_users(client, auth_headers, admin_user):
    response = await client.get("/users?page=1&page_size=10", headers=auth_headers)
    assert response.status_code == 200, response.text

    data = response.json()
    assert "items" in data
    assert data["total"] >= 1


@pytest.mark.asyncio
async def test_create_user(client, auth_headers):
    response = await client.post(
        "/users",
        headers=auth_headers,
        json={
            "email": "operator@example.com",
            "full_name": "Operator User",
            "password": "Operator123!",
            "role": "OPERATOR",
        },
    )
    assert response.status_code == 201, response.text

    data = response.json()
    assert data["email"] == "operator@example.com"
    assert data["role"] == "OPERATOR"


@pytest.mark.asyncio
async def test_get_user_detail(client, auth_headers, admin_user):
    response = await client.get(f"/users/{admin_user.id}", headers=auth_headers)
    assert response.status_code == 200, response.text

    data = response.json()
    assert data["id"] == admin_user.id


@pytest.mark.asyncio
async def test_update_user_role(client, auth_headers):
    create_response = await client.post(
        "/users",
        headers=auth_headers,
        json={
            "email": "viewer@example.com",
            "full_name": "Viewer User",
            "password": "Viewer123!",
            "role": "VIEWER",
        },
    )
    assert create_response.status_code == 201, create_response.text
    user_id = create_response.json()["id"]

    update_response = await client.patch(
        f"/users/{user_id}/role",
        headers=auth_headers,
        json={"role": "APPROVER"},
    )
    assert update_response.status_code == 200, update_response.text
    assert update_response.json()["role"] == "APPROVER"
