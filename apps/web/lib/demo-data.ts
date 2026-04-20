export const demoUser = {
  id: "demo-admin-1",
  email: "admin@example.com",
  full_name: "System Admin",
  role: "ADMIN",
  is_active: true,
  is_verified: true,
  created_at: "2026-04-20T18:39:51.580425Z",
  updated_at: "2026-04-20T19:11:40.392365Z",
};

export const demoDashboard = {
  users_total: 4,
  definitions_total: 3,
  active_definitions: 3,
  runs_total: 16,
  approvals_total: 15,
  pending_approvals: 3,
  known_run_states: 4,
  audit_total: 129,
  workflow_runs_by_status: {
    PENDING: 4,
    WAITING_APPROVAL: 3,
    COMPLETED: 7,
    FAILED: 2,
  },
  recent_runs: [
    {
      id: "run-001",
      definition_id: "def-001",
      status: "WAITING_APPROVAL",
      request_id: "REQ-1001",
      status_message: "Waiting for manager approval",
      current_step_id: "approve_step",
      created_at: "2026-04-20T18:00:00Z",
      updated_at: "2026-04-20T18:02:00Z",
      completed_at: null,
    },
    {
      id: "run-002",
      definition_id: "def-002",
      status: "COMPLETED",
      request_id: "REQ-1002",
      status_message: "Workflow completed successfully",
      current_step_id: "end_step",
      created_at: "2026-04-20T17:00:00Z",
      updated_at: "2026-04-20T17:05:00Z",
      completed_at: "2026-04-20T17:05:00Z",
    },
  ],
  recent_approvals: [
    {
      id: "approval-001",
      run_id: "run-001",
      step_run_id: "step-001",
      status: "PENDING",
      required_role: "APPROVER",
      prompt_message: "Approve this request",
      decision_note: null,
      expires_at: "2026-04-21T18:00:00Z",
      created_at: "2026-04-20T18:00:00Z",
    },
  ],
};

export const demoDefinitions = [
  {
    id: "def-001",
    name: "Incident Response Flow",
    slug: "incident-response-flow",
    description: "Critical incident approval then notify then finish",
    version: 1,
    is_active: true,
    tags: ["demo", "incident", "ops"],
    created_by: "demo-admin-1",
    created_at: "2026-04-20T16:00:00Z",
    updated_at: "2026-04-20T16:00:00Z",
    definition: {
      entry_point: "approve_step",
      steps: [
        {
          id: "approve_step",
          type: "APPROVAL",
          name: "Manager approval",
          config: { message: "Approve incident escalation" },
          on_approve: "notify_step",
          on_reject: "end_step",
        },
        {
          id: "notify_step",
          type: "SLACK_MESSAGE",
          name: "Notify ops channel",
          config: { channel: "ops-alerts", message: "Incident approved" },
          on_success: "end_step",
        },
      ],
    },
  },
  {
    id: "def-002",
    name: "Finance Release Flow",
    slug: "finance-release-flow",
    description: "Finance approval then email then finish",
    version: 1,
    is_active: true,
    tags: ["demo", "finance"],
    created_by: "demo-admin-1",
    created_at: "2026-04-20T16:10:00Z",
    updated_at: "2026-04-20T16:10:00Z",
    definition: {
      entry_point: "approve_step",
      steps: [],
    },
  },
];

export const demoRunsPage = {
  items: [
    {
      id: "run-001",
      definition_id: "def-001",
      status: "WAITING_APPROVAL",
      current_step_id: "approve_step",
      status_message: "Waiting for manager approval",
      context: { request_id: "REQ-1001", source: "demo" },
      created_at: "2026-04-20T18:00:00Z",
      updated_at: "2026-04-20T18:02:00Z",
      completed_at: null,
    },
    {
      id: "run-002",
      definition_id: "def-002",
      status: "COMPLETED",
      current_step_id: "end_step",
      status_message: "Completed",
      context: { request_id: "REQ-1002", source: "demo" },
      created_at: "2026-04-20T17:00:00Z",
      updated_at: "2026-04-20T17:05:00Z",
      completed_at: "2026-04-20T17:05:00Z",
    },
  ],
  total: 2,
  page: 1,
  page_size: 10,
  pages: 1,
};

export const demoApprovalsPage = {
  items: [
    {
      id: "approval-001",
      run_id: "run-001",
      step_run_id: "step-001",
      status: "PENDING",
      required_role: "APPROVER",
      prompt_message: "Approve this request",
      decision_note: null,
      expires_at: "2026-04-21T18:00:00Z",
      created_at: "2026-04-20T18:00:00Z",
    },
  ],
  total: 1,
  page: 1,
  page_size: 10,
  pages: 1,
};

export const demoAuditPage = {
  items: [
    {
      id: "audit-001",
      action: "APPROVAL_REQUESTED",
      entity_type: "approval_request",
      entity_id: "approval-001",
      actor_id: "demo-admin-1",
      actor_email: "admin@example.com",
      before_state: null,
      after_state: { status: "PENDING" },
      metadata_json: { source: "demo" },
      run_id: "run-001",
      created_at: "2026-04-20T18:00:00Z",
    },
  ],
  total: 1,
  page: 1,
  page_size: 10,
  pages: 1,
};

export const demoUsersPage = {
  items: [
    demoUser,
    {
      id: "demo-approver-1",
      email: "approver@example.com",
      full_name: "Approver User",
      role: "APPROVER",
      is_active: true,
      is_verified: true,
      created_at: "2026-04-20T18:00:00Z",
      updated_at: "2026-04-20T18:00:00Z",
    },
  ],
  total: 2,
  page: 1,
  page_size: 10,
  pages: 1,
};
