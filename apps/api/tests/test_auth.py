import pytest


@pytest.mark.asyncio
async def test_login_invalid_credentials_returns_401(client):
    response = await client.post(
        "/auth/login",
        json={
            "email": "wrong@example.com",
            "password": "wrong-password",
        },
    )
    assert response.status_code in (401, 403)


@pytest.mark.asyncio
async def test_me_requires_auth(client):
    response = await client.get("/auth/me")
    assert response.status_code in (401, 403)
