from typing import TYPE_CHECKING, List, Optional

from sqlalchemy import Boolean, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from database import Base
from models.base import UUIDPrimaryKeyMixin, TimestampMixin, UserRole

if TYPE_CHECKING:
    from models.workflow_run import WorkflowRun
    from models.approval import ApprovalRequest
    from models.audit_log import AuditLog


class User(Base, UUIDPrimaryKeyMixin, TimestampMixin):
    __tablename__ = "users"

    email: Mapped[str] = mapped_column(String(320), unique=True, nullable=False, index=True)
    full_name: Mapped[str] = mapped_column(String(200), nullable=False)
    password_hash: Mapped[str] = mapped_column(String(200), nullable=False)
    role: Mapped[str] = mapped_column(String(50), nullable=False, default=UserRole.VIEWER.value)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    is_verified: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    triggered_runs: Mapped[List["WorkflowRun"]] = relationship(
        "WorkflowRun",
        back_populates="triggered_by_user",
        foreign_keys="WorkflowRun.triggered_by",
    )
    approval_decisions: Mapped[List["ApprovalRequest"]] = relationship(
        "ApprovalRequest",
        back_populates="decided_by_user",
        foreign_keys="ApprovalRequest.decided_by",
    )
    audit_logs: Mapped[List["AuditLog"]] = relationship(
        "AuditLog",
        back_populates="actor",
        foreign_keys="AuditLog.actor_id",
    )

    @property
    def is_admin(self) -> bool:
        return self.role == UserRole.ADMIN.value

    @property
    def can_approve(self) -> bool:
        return self.role in (UserRole.ADMIN.value, UserRole.APPROVER.value)

    @property
    def can_trigger(self) -> bool:
        return self.role in (UserRole.ADMIN.value, UserRole.OPERATOR.value)
