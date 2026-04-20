import asyncio

from sqlalchemy import select

from auth.security import hash_password
from config import settings
from database import async_session_factory
from models.user import User
from models.base import UserRole


async def seed_admin():
    async with async_session_factory() as session:
        result = await session.execute(
            select(User).where(User.email == settings.seed_admin_email)
        )
        existing = result.scalar_one_or_none()

        if existing:
            print(f"Admin already exists: {existing.email}")
            return

        user = User(
            email=settings.seed_admin_email,
            full_name="System Admin",
            password_hash=hash_password(settings.seed_admin_password),
            role=UserRole.ADMIN.value,
            is_active=True,
            is_verified=True,
        )

        session.add(user)
        await session.commit()
        print(f"Admin created: {user.email}")


if __name__ == "__main__":
    asyncio.run(seed_admin())
