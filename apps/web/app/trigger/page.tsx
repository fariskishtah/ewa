"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import { useToast } from "@/components/ToastProvider";
import { fetchWithAuth, postWithAuth, WorkflowDefinition } from "@/lib/api";

type TriggerResponse = {
  id: string;
  definition_id: string;
  status: string;
  triggered_by: string | null;
  context: Record<string, unknown>;
  current_step_id: string | null;
  status_message: string | null;
  completed_at: string | null;
  created_at: string;
  updated_at: string;
};

type StepDef = {
  id?: string;
  type?: string;
  name?: string;
};

export default function TriggerPage() {
  return (
    <AuthGuard>
      <TriggerContent />
    </AuthGuard>
  );
}

function TriggerContent() {
  const searchParams = useSearchParams();
  const preselectedDefinitionId = searchParams.get("definition_id") || "";
  const { pushToast } = useToast();

  const [definitions, setDefinitions] = useState<WorkflowDefinition[]>([]);
  const [selectedDefinitionId, setSelectedDefinitionId] = useState("");
  const [requestId, setRequestId] = useState("");
  const [source, setSource] = useState("ui_trigger");
  const [requestedBy, setRequestedBy] = useState("admin@example.com");
  const [extraJson, setExtraJson] = useState("{}");
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState<TriggerResponse | null>(null);

  const selectedDefinition = useMemo(
    () => definitions.find((x) => x.id === selectedDefinitionId) || null,
    [definitions, selectedDefinitionId]
  );

  const selectedSteps = useMemo(() => {
    const raw = selectedDefinition?.definition as { steps?: StepDef[] } | undefined;
    return raw?.steps || [];
  }, [selectedDefinition]);

  const stepTypes = useMemo(() => {
    return Array.from(new Set(selectedSteps.map((x) => x.type).filter(Boolean))) as string[];
  }, [selectedSteps]);

  useEffect(() => {
    loadDefinitions();
  }, []);

  async function loadDefinitions() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      const res = await fetchWithAuth<WorkflowDefinition[]>("/workflows/definitions", token);
      setDefinitions(res);

      if (preselectedDefinitionId && res.some((x) => x.id === preselectedDefinitionId)) {
        setSelectedDefinitionId(preselectedDefinitionId);
      } else if (res.length > 0) {
        setSelectedDefinitionId((prev) => prev || res[0].id);
      }
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to load definitions";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setLoading(false);
    }
  }

  function applyPreset(kind: "basic" | "ops" | "incident" | "finance") {
    const baseRequestId = requestId || `REQ-${Date.now()}`;

    if (kind === "basic") {
      setExtraJson(JSON.stringify({ priority: "normal", team: "general" }, null, 2));
      setSource("ui_trigger");
      setRequestId(baseRequestId);
      pushToast("info", "Basic preset applied.");
      return;
    }

    if (kind === "ops") {
      setExtraJson(
        JSON.stringify(
          {
            priority: "high",
            team: "ops",
            environment: "production",
            requested_reason: "manual operational trigger",
          },
          null,
          2
        )
      );
      setSource("ops_console");
      setRequestId(baseRequestId);
      pushToast("info", "Ops preset applied.");
      return;
    }

    if (kind === "incident") {
      setExtraJson(
        JSON.stringify(
          {
            priority: "critical",
            incident_id: `INC-${Date.now()}`,
            team: "incident-response",
            severity: "sev2",
          },
          null,
          2
        )
      );
      setSource("incident_console");
      setRequestId(baseRequestId);
      pushToast("info", "Incident preset applied.");
      return;
    }

    setExtraJson(
      JSON.stringify(
        {
          priority: "high",
          department: "finance",
          approval_scope: "payment-release",
          amount_band: "mid",
        },
        null,
        2
      )
    );
    setSource("finance_console");
    setRequestId(baseRequestId);
    pushToast("info", "Finance preset applied.");
  }

  async function triggerWorkflow() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setSubmitting(true);
    setError("");
    setSuccess(null);

    try {
      const parsedExtra = extraJson.trim() ? JSON.parse(extraJson) : {};

      const payload = {
        context: {
          request_id: requestId || `REQ-${Date.now()}`,
          source,
          requested_by: requestedBy,
          ...parsedExtra,
        },
      };

      const res = await postWithAuth<TriggerResponse>(
        `/workflows/definitions/${selectedDefinitionId}/trigger`,
        token,
        payload
      );

      setSuccess(res);
      pushToast("success", `Workflow triggered successfully: ${res.id}`);
    } catch (err) {
      const msg =
        err instanceof SyntaxError
          ? "Extra context JSON is invalid."
          : err instanceof Error
          ? err.message
          : "Trigger failed";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <AppShell
      title="Trigger Workflow"
      subtitle="Start a new workflow run from the admin UI using a selected workflow definition and prebuilt context presets."
    >
      <div className="card section">
        <div className="toolbar">
          <div className="small-muted">{definitions.length} workflow definition(s) available</div>

          <button onClick={loadDefinitions} className="button button-secondary">
            Refresh Definitions
          </button>
        </div>

        {loading ? <div className="loading-text">Loading workflow definitions...</div> : null}
        {error ? <div className="alert-error">{error}</div> : null}

        {success ? (
          <div className="success-box">
            Workflow triggered successfully. Run ID: {success.id}
            <div style={{ marginTop: 10 }} className="action-row">
              <Link href={`/runs/${success.id}`} className="button button-primary">
                Open Run Details
              </Link>
              <Link href="/approvals" className="button button-secondary">
                Open Approvals
              </Link>
            </div>
          </div>
        ) : null}

        {!loading ? (
          <div className="form-grid">
            <div>
              <label className="field-label">Workflow Definition</label>
              <select
                className="select"
                value={selectedDefinitionId}
                onChange={(e) => setSelectedDefinitionId(e.target.value)}
              >
                {definitions.map((definition) => (
                  <option key={definition.id} value={definition.id}>
                    {definition.name} ({definition.slug})
                  </option>
                ))}
              </select>
            </div>

            {selectedDefinition ? (
              <>
                <div className="info-note">
                  Selected: <strong>{selectedDefinition.name}</strong> • {selectedDefinition.slug}
                  <br />
                  Version: {selectedDefinition.version} • Status:{" "}
                  {selectedDefinition.is_active ? "ACTIVE" : "INACTIVE"}
                </div>

                <div>
                  <label className="field-label">Detected Step Types</label>
                  <div className="tags-row">
                    {stepTypes.length ? (
                      stepTypes.map((type) => (
                        <span key={type} className="tag-chip">
                          {type}
                        </span>
                      ))
                    ) : (
                      <span className="tag-chip">No step types detected</span>
                    )}
                  </div>
                </div>
              </>
            ) : null}

            <div>
              <label className="field-label">Request ID</label>
              <input
                className="input"
                value={requestId}
                onChange={(e) => setRequestId(e.target.value)}
                placeholder="REQ-1001"
              />
            </div>

            <div>
              <label className="field-label">Source</label>
              <input
                className="input"
                value={source}
                onChange={(e) => setSource(e.target.value)}
              />
            </div>

            <div>
              <label className="field-label">Requested By</label>
              <input
                className="input"
                value={requestedBy}
                onChange={(e) => setRequestedBy(e.target.value)}
              />
            </div>

            <div>
              <label className="field-label">Context Presets</label>
              <div className="preset-row">
                <button type="button" className="button button-secondary" onClick={() => applyPreset("basic")}>
                  Basic
                </button>
                <button type="button" className="button button-secondary" onClick={() => applyPreset("ops")}>
                  Ops
                </button>
                <button type="button" className="button button-secondary" onClick={() => applyPreset("incident")}>
                  Incident
                </button>
                <button type="button" className="button button-secondary" onClick={() => applyPreset("finance")}>
                  Finance
                </button>
              </div>
            </div>

            <div>
              <label className="field-label">Extra Context JSON</label>
              <textarea
                className="textarea"
                value={extraJson}
                onChange={(e) => setExtraJson(e.target.value)}
                placeholder='{"priority":"high","team":"ops"}'
              />
            </div>

            <div className="form-actions">
              <button
                className="button button-primary"
                disabled={submitting || !selectedDefinitionId}
                onClick={triggerWorkflow}
              >
                {submitting ? "Triggering..." : "Trigger Workflow"}
              </button>

              <Link href="/runs" className="button button-secondary">
                Go to Runs
              </Link>
            </div>
          </div>
        ) : null}
      </div>
    </AppShell>
  );
}
