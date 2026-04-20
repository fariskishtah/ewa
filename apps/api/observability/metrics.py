from prometheus_client import Counter, Histogram, Gauge

workflow_trigger_total = Counter(
    "ewa_workflow_trigger_total",
    "Total number of workflow triggers",
    ["workflow_slug"],
)

workflow_completed_total = Counter(
    "ewa_workflow_completed_total",
    "Total number of completed workflows",
    ["workflow_slug", "status"],
)

step_execution_total = Counter(
    "ewa_step_execution_total",
    "Total number of step executions",
    ["step_type", "status"],
)

approval_decision_total = Counter(
    "ewa_approval_decision_total",
    "Total number of approval decisions",
    ["decision"],
)

workflow_execution_seconds = Histogram(
    "ewa_workflow_execution_seconds",
    "Workflow execution duration in seconds",
    ["workflow_slug"],
)

step_execution_seconds = Histogram(
    "ewa_step_execution_seconds",
    "Step execution duration in seconds",
    ["step_type"],
)

active_workflows_gauge = Gauge(
    "ewa_active_workflows_gauge",
    "Currently active workflow runs",
    multiprocess_mode="livesum",
)
