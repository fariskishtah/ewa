from datetime import datetime
from typing import TYPE_CHECKING, Any, Dict, List, Optional

from sqlalchemy import DateTime, ForeignKey, Integer, String, Text
from sqlalchemy.dialects.postgresql import JSONB, UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from database import Base
from models.base import UUIDPrimaryKeyMixin, TimestampMixin, WorkflowStatus, StepRunStatus

if TYPE_CHECKING:
    from models.workflow_definition import WorkflowDefinition
    from models.user import User
    from models.approval import ApprovalRequest


class WorkflowRun(Base, UUIDPrimaryKeyMixin, TimestampMixin):
    __tablename__ = "workflow_runs"

    definition_id: Mapped[str] = mapped_column(
        UUID(as_uuid=False),
        ForeignKey("workflow_definitions.id", ondelete="RESTRICT"),
        nullable=False,
        index=True,
    )
    status: Mapped[str] = mapped_column(
        String(50),
        nullable=False,
        default=WorkflowStatus.PENDING.value,
        index=True,
    )
    triggered_by: Mapped[Optional[str]] = mapped_column(
        UUID(as_uuid=False),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )

    context: Mapped[Dict[str, Any]] = mapped_column(JSONB, nullable=False, default=dict)
    current_step_id: Mapped[Optional[str]] = mapped_column(String(100), nullable=True)
    status_message: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    completed_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    arq_job_id: Mapped[Optional[str]] = mapped_column(String(200), nullable=True)

    definition: Mapped["WorkflowDefinition"] = relationship("WorkflowDefinition", back_populates="runs")
    triggered_by_user: Mapped[Optional["User"]] = relationship(
        "User",
        back_populates="triggered_runs",
        foreign_keys=[triggered_by],
    )
    step_runs: Mapped[List["StepRun"]] = relationship(
        "StepRun",
        back_populates="run",
        cascade="all, delete-orphan",
        order_by="StepRun.created_at",
    )

    @property
    def is_terminal(self) -> bool:
        return self.status in (
            WorkflowStatus.COMPLETED.value,
            WorkflowStatus.FAILED.value,
            WorkflowStatus.CANCELLED.value,
        )


class StepRun(Base, UUIDPrimaryKeyMixin, TimestampMixin):
    __tablename__ = "step_runs"

    run_id: Mapped[str] = mapped_column(
        UUID(as_uuid=False),
        ForeignKey("workflow_runs.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    step_id: Mapped[str] = mapped_column(String(100), nullable=False)
    step_name: Mapped[str] = mapped_column(String(200), nullable=False)
    step_type: Mapped[str] = mapped_column(String(50), nullable=False)

    status: Mapped[str] = mapped_column(
        String(50),
        nullable=False,
        default=StepRunStatus.PENDING.value,
        index=True,
    )

    config_snapshot: Mapped[Dict[str, Any]] = mapped_column(JSONB, nullable=False, default=dict)
    input_data: Mapped[Optional[Dict[str, Any]]] = mapped_column(JSONB, nullable=True)
    output_data: Mapped[Optional[Dict[str, Any]]] = mapped_column(JSONB, nullable=True)
    error_message: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    error_detail: Mapped[Optional[Dict[str, Any]]] = mapped_column(JSONB, nullable=True)

    attempt_number: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    max_attempts: Mapped[int] = mapped_column(Integer, default=1, nullable=False)

    started_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    completed_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)

    run: Mapped["WorkflowRun"] = relationship("WorkflowRun", back_populates="step_runs")
    approval_requests: Mapped[List["ApprovalRequest"]] = relationship(
        "ApprovalRequest",
        back_populates="step_run",
        cascade="all, delete-orphan",
    )

    @property
    def duration_seconds(self) -> Optional[float]:
        if self.started_at and self.completed_at:
            return (self.completed_at - self.started_at).total_seconds()
        return None
