import asyncio
import json

import httpx


BASE = "http://localhost:8000"
EMAIL = "admin@example.com"
PASSWORD = "Admin1234!"


async def main():
    async with httpx.AsyncClient(timeout=20.0) as client:
        login = await client.post(
            f"{BASE}/auth/login",
            json={"email": EMAIL, "password": PASSWORD},
        )
        login.raise_for_status()
        token = login.json()["access_token"]

        headers = {"Authorization": f"Bearer {token}"}

        checks = [
            ("dashboard", "/dashboard/summary"),
            ("definitions", "/workflows/definitions"),
            ("runs", "/workflows/runs?page=1&page_size=5"),
            ("approvals", "/approvals?page=1&page_size=5"),
            ("audit", "/audit/logs?page=1&page_size=5"),
            ("users", "/users"),
        ]

        results = {}
        for name, path in checks:
            response = await client.get(f"{BASE}{path}", headers=headers)
            results[name] = {
                "status_code": response.status_code,
                "ok": response.status_code == 200,
            }

        print(json.dumps(results, indent=2))


if __name__ == "__main__":
    asyncio.run(main())
