from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    environment: str = "development"
    debug: bool = True

    secret_key: str = "change-me"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 60

    database_url: str = "postgresql+asyncpg://postgres:postgres@postgres:5432/workflow_agent"
    database_pool_size: int = 10
    database_max_overflow: int = 20
    database_pool_timeout: int = 30
    database_pool_recycle: int = 1800
    database_echo: bool = False

    redis_url: str = "redis://redis:6379/0"

    cors_origins: str = "*"
    use_mock_integrations: bool = True

    prometheus_multiproc_dir: str = "/tmp/prometheus"

    seed_admin_email: str = "admin@example.com"
    seed_admin_password: str = "Admin1234!"
    seed_admin_full_name: str = "System Admin"

    model_config = SettingsConfigDict(
        env_file=".env",
        extra="ignore",
        case_sensitive=False,
    )


settings = Settings()
