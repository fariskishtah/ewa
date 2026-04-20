from datetime import datetime
from typing import Any, Dict, List, Optional

from pydantic import BaseModel, ConfigDict, Field, field_validator

from models.base import ApprovalStatus


class RetryConfig(BaseModel):
    max_attempts: int = Field(default=1, ge=1, le=10)
    backoff_seconds: int = Field(default=30, ge=0)


class StepDefinition(BaseModel):
    id: str = Field(..., pattern=r"^[a-zA-Z0-9_-]+$")
    type: str
    name: str
    config: Dict[str, Any] = Field(default_factory=dict)
    on_success: Optional[str] = None
    on_failure: Optional[str] = None
    on_approve: Optional[str] = None
    on_reject: Optional[str] = None
    retry: RetryConfig = Field(default_factory=RetryConfig)


class WorkflowDAG(BaseModel):
    entry_point: str
    steps: List[StepDefinition]

    @field_validator("steps")
    @classmethod
    def step_ids_unique(cls, v: List[StepDefinition]) -> List[StepDefinition]:
        ids = [s.id for s in v]
        if len(ids) != len(set(ids)):
            raise ValueError("Step IDs must be unique within a workflow definition")
        return v


class WorkflowDefinitionCreate(BaseModel):
    name: str = Field(..., min_length=1, max_length=200)
    slug: str = Field(..., pattern=r"^[a-z0-9-]+$", min_length=1, max_length=100)
    description: Optional[str] = None
    definition: WorkflowDAG
    tags: List[str] = Field(default_factory=list)


class WorkflowDefinitionOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    name: str
    slug: str
    description: Optional[str]
    version: int
    is_active: bool
    created_by: Optional[str]
    definition: Dict[str, Any]
    tags: Optional[List[str]]
    created_at: datetime
    updated_at: datetime


class TriggerWorkflowRequest(BaseModel):
    context: Dict[str, Any] = Field(default_factory=dict)


class StepRunOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    step_id: str
    step_name: str
    step_type: str
    status: str
    attempt_number: int
    max_attempts: int
    input_data: Optional[Dict[str, Any]]
    output_data: Optional[Dict[str, Any]]
    error_message: Optional[str]
    started_at: Optional[datetime]
    completed_at: Optional[datetime]
    created_at: datetime


class WorkflowRunOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    definition_id: str
    status: str
    triggered_by: Optional[str]
    context: Dict[str, Any]
    current_step_id: Optional[str]
    status_message: Optional[str]
    completed_at: Optional[datetime]
    created_at: datetime
    updated_at: datetime


class WorkflowRunDetail(WorkflowRunOut):
    step_runs: List[StepRunOut] = []


class ApprovalDecisionRequest(BaseModel):
    decision: ApprovalStatus
    note: Optional[str] = Field(None, max_length=2000)

    @field_validator("decision")
    @classmethod
    def must_be_decided(cls, v: ApprovalStatus) -> ApprovalStatus:
        if v not in (ApprovalStatus.APPROVED, ApprovalStatus.REJECTED):
            raise ValueError("Decision must be APPROVED or REJECTED")
        return v


class ApprovalRequestOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    run_id: str
    step_run_id: str
    status: str
    required_role: Optional[str]
    prompt_message: str
    context_snapshot: Optional[Dict[str, Any]]
    decided_by: Optional[str]
    decided_at: Optional[datetime]
    decision_note: Optional[str]
    expires_at: Optional[datetime]
    created_at: datetime


class ApprovalDecisionRequest(BaseModel):
    decision: ApprovalStatus
    note: Optional[str] = Field(None, max_length=2000)

    @field_validator("decision")
    @classmethod
    def must_be_decided(cls, v: ApprovalStatus) -> ApprovalStatus:
        if v not in (ApprovalStatus.APPROVED, ApprovalStatus.REJECTED):
            raise ValueError("Decision must be APPROVED or REJECTED")
        return v


class AuditLogOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    action: str
    entity_type: str
    entity_id: Optional[str]
    actor_id: Optional[str]
    actor_email: Optional[str]
    before_state: Optional[Dict[str, Any]]
    after_state: Optional[Dict[str, Any]]
    metadata_json: Optional[Dict[str, Any]]
    run_id: Optional[str]
    created_at: datetime
    updated_at: datetime


class PaginatedResponse(BaseModel):
    items: list[Any]
    total: int
    page: int
    page_size: int
    pages: int
