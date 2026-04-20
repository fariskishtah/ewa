from arq.connections import RedisSettings
from config import settings


async def ping_job(ctx):
    return {"ok": True, "worker": "running"}


class WorkerSettings:
    functions = [ping_job]
    redis_settings = RedisSettings.from_dsn(settings.redis_url)
