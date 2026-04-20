from typing import Protocol, Any
import smtplib
from email.message import EmailMessage
import uuid

from config import settings


class EmailClientProtocol(Protocol):
    async def send_email(
        self,
        *,
        to: str,
        subject: str,
        body: str,
        cc: str | None = None,
        bcc: str | None = None,
    ) -> dict[str, Any]:
        ...


class MockEmailClient:
    async def send_email(
        self,
        *,
        to: str,
        subject: str,
        body: str,
        cc: str | None = None,
        bcc: str | None = None,
    ) -> dict[str, Any]:
        return {
            "provider": "mock_email",
            "message_id": f"mock-email-{uuid.uuid4()}",
            "to": to,
            "subject": subject,
            "body": body,
            "cc": cc,
            "bcc": bcc,
            "sent": True,
        }


class RealEmailClient:
    def __init__(
        self,
        *,
        smtp_host: str,
        smtp_port: int,
        smtp_user: str,
        smtp_password: str,
        email_from: str,
        email_from_name: str,
    ):
        self.smtp_host = smtp_host
        self.smtp_port = smtp_port
        self.smtp_user = smtp_user
        self.smtp_password = smtp_password
        self.email_from = email_from
        self.email_from_name = email_from_name

    async def send_email(
        self,
        *,
        to: str,
        subject: str,
        body: str,
        cc: str | None = None,
        bcc: str | None = None,
    ) -> dict[str, Any]:
        if not self.smtp_host or not self.email_from:
            raise ValueError("SMTP settings are incomplete")

        msg = EmailMessage()
        msg["Subject"] = subject
        msg["From"] = f"{self.email_from_name} <{self.email_from}>"
        msg["To"] = to
        if cc:
            msg["Cc"] = cc
        if bcc:
            msg["Bcc"] = bcc
        msg.set_content(body)

        with smtplib.SMTP(self.smtp_host, self.smtp_port, timeout=20) as server:
            try:
                server.starttls()
            except Exception:
                pass
            if self.smtp_user:
                server.login(self.smtp_user, self.smtp_password)
            server.send_message(msg)

        return {
            "provider": "smtp",
            "message_id": f"smtp-{uuid.uuid4()}",
            "to": to,
            "subject": subject,
            "body": body,
            "cc": cc,
            "bcc": bcc,
            "sent": True,
        }


def get_email_client() -> EmailClientProtocol:
    if settings.use_mock_integrations:
        return MockEmailClient()
    return RealEmailClient(
        smtp_host=settings.smtp_host,
        smtp_port=settings.smtp_port,
        smtp_user=settings.smtp_user,
        smtp_password=settings.smtp_password,
        email_from=settings.email_from,
        email_from_name=settings.email_from_name,
    )
