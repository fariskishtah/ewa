import asyncio

from sqlalchemy import select

from auth.security import hash_password
from config import settings
from database import async_session_factory
from models.base import UserRole
from models.user import User


async def seed_admin():
    admin_email = getattr(settings, "seed_admin_email", "admin@example.com")
    admin_password = getattr(settings, "seed_admin_password", "Admin1234!")
    admin_full_name = getattr(settings, "seed_admin_full_name", "System Admin")

    async with async_session_factory() as db:
        existing = (
            await db.execute(
                select(User).where(User.email == admin_email)
            )
        ).scalar_one_or_none()

        if existing:
            print(f"seed_admin skipped: admin already exists ({admin_email})")
            return

        user = User(
            email=admin_email,
            full_name=admin_full_name,
            password_hash=hash_password(admin_password),
            role=UserRole.ADMIN,
            is_active=True,
            is_verified=True,
        )
        db.add(user)
        await db.commit()
        print(f"seed_admin complete: created admin {admin_email}")


if __name__ == "__main__":
    asyncio.run(seed_admin())
