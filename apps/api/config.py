from functools import lru_cache
from typing import List
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    app_name: str = "Enterprise Workflow Agent"
    app_version: str = "0.1.0"
    debug: bool = False
    environment: str = "development"

    database_url: str = "postgresql+asyncpg://ewa:ewa_dev_pass@localhost:5432/workflow_agent"
    database_pool_size: int = 10
    database_max_overflow: int = 20
    database_echo: bool = False

    redis_url: str = "redis://localhost:6379"
    arq_max_jobs: int = 10
    arq_job_timeout: int = 3600

    secret_key: str = "dev-secret-key-change-in-prod-32chars!!"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 60
    refresh_token_expire_days: int = 7

    cors_origins: str = "http://localhost:3000,http://localhost:8000"

    @property
    def cors_origins_list(self) -> List[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]

    use_mock_integrations: bool = True

    slack_bot_token: str = ""
    slack_signing_secret: str = ""

    jira_base_url: str = ""
    jira_email: str = ""
    jira_api_token: str = ""
    jira_default_project: str = "OPS"

    smtp_host: str = "localhost"
    smtp_port: int = 1025
    smtp_user: str = ""
    smtp_password: str = ""
    email_from: str = "no-reply@example.com"
    email_from_name: str = "Workflow Agent"

    log_level: str = "INFO"
    otel_enabled: bool = False
    otel_endpoint: str = "http://localhost:4317"
    prometheus_enabled: bool = True

    seed_admin_email: str = "admin@example.com"
    seed_admin_password: str = "Admin1234!"

    default_step_timeout: int = 300
    default_approval_expire_hours: int = 48


@lru_cache()
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
