from datetime import datetime, timezone
from typing import TYPE_CHECKING, Optional

from sqlalchemy import DateTime, ForeignKey, String, Text
from sqlalchemy.dialects.postgresql import JSONB, UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from database import Base
from models.base import UUIDPrimaryKeyMixin, TimestampMixin, ApprovalStatus

if TYPE_CHECKING:
    from models.workflow_run import StepRun
    from models.user import User


class ApprovalRequest(Base, UUIDPrimaryKeyMixin, TimestampMixin):
    __tablename__ = "approval_requests"

    run_id: Mapped[str] = mapped_column(
        UUID(as_uuid=False),
        ForeignKey("workflow_runs.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    step_run_id: Mapped[str] = mapped_column(
        UUID(as_uuid=False),
        ForeignKey("step_runs.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )

    status: Mapped[str] = mapped_column(
        String(50),
        nullable=False,
        default=ApprovalStatus.PENDING.value,
        index=True,
    )

    required_role: Mapped[Optional[str]] = mapped_column(String(50), nullable=True)
    assigned_to_user_id: Mapped[Optional[str]] = mapped_column(
        UUID(as_uuid=False),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
    )

    prompt_message: Mapped[str] = mapped_column(Text, nullable=False)
    context_snapshot: Mapped[Optional[dict]] = mapped_column(JSONB, nullable=True)

    decided_by: Mapped[Optional[str]] = mapped_column(
        UUID(as_uuid=False),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
    )
    decided_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    decision_note: Mapped[Optional[str]] = mapped_column(Text, nullable=True)

    expires_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True, index=True)

    step_run: Mapped["StepRun"] = relationship("StepRun", back_populates="approval_requests")
    decided_by_user: Mapped[Optional["User"]] = relationship(
        "User",
        back_populates="approval_decisions",
        foreign_keys=[decided_by],
    )

    @property
    def is_expired(self) -> bool:
        if self.expires_at is None:
            return False
        return datetime.now(timezone.utc) > self.expires_at

    @property
    def is_pending(self) -> bool:
        return self.status == ApprovalStatus.PENDING.value
