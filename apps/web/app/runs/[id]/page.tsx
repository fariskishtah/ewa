"use client";

import Link from "next/link";
import { useParams } from "next/navigation";
import { useEffect, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import { fetchWithAuth, postWithAuth } from "@/lib/api";

type StepRun = {
  id: string;
  step_id: string;
  step_name: string;
  step_type: string;
  status: string;
  attempt_number: number;
  max_attempts: number;
  input_data: Record<string, unknown> | null;
  output_data: Record<string, unknown> | null;
  error_message: string | null;
  started_at: string | null;
  completed_at: string | null;
  created_at: string;
};

type RunDetail = {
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
  step_runs: StepRun[];
};

export default function RunDetailPage() {
  return (
    <AuthGuard>
      <RunDetailContent />
    </AuthGuard>
  );
}

function RunDetailContent() {
  const params = useParams();
  const runId = params.id as string;

  const [data, setData] = useState<RunDetail | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  async function loadRun() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      const res = await fetchWithAuth<RunDetail>(`/workflows/runs/${runId}`, token);
      setData(res);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to load run details");
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    if (runId) loadRun();
  }, [runId]);

  async function runAction(action: "resume" | "retry" | "cancel") {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    try {
      await postWithAuth(`/operator/runs/${runId}/${action}`, token);
      await loadRun();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Action failed");
    }
  }

  const requestId = (data?.context?.request_id as string) || runId;

  return (
    <AppShell
      title="Run Details"
      subtitle="Execution timeline, current workflow state, and step-level trace for a single run."
    >
      <div className="toolbar">
        <Link href="/runs" className="button button-secondary">
          Back to Runs
        </Link>

        <div className="action-row">
          <button className="button button-secondary" onClick={() => runAction("resume")}>
            Resume
          </button>
          <button className="button button-secondary" onClick={() => runAction("retry")}>
            Retry
          </button>
          <button className="button button-danger" onClick={() => runAction("cancel")}>
            Cancel
          </button>
        </div>
      </div>

      {loading ? <div className="loading-text">Loading run details...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {data ? (
        <>
          <div className="info-grid">
            <div className="card info-card">
              <div className="info-label">Request ID</div>
              <div className="info-value">{requestId}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Status</div>
              <div className="info-value">
                <StatusBadge status={data.status} />
              </div>
            </div>

            <div className="card info-card">
              <div className="info-label">Current Step</div>
              <div className="info-value">{data.current_step_id || "-"}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Status Message</div>
              <div className="info-value">{data.status_message || "-"}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Definition ID</div>
              <div className="info-value log-code">{data.definition_id}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Run ID</div>
              <div className="info-value log-code">{data.id}</div>
            </div>
          </div>

          <section className="card section">
            <h2 className="section-title">Context</h2>
            <div className="json-box">{JSON.stringify(data.context, null, 2)}</div>
          </section>

          <section className="card section">
            <h2 className="section-title">Execution Timeline</h2>

            {data.step_runs.length === 0 ? (
              <div className="empty-state">No step runs recorded for this workflow run.</div>
            ) : (
              <div className="timeline">
                {data.step_runs.map((step) => (
                  <div key={step.id} className="timeline-item">
                    <div className={`timeline-dot ${dotClass(step.status)}`} />

                    <div className="list-card">
                      <div className="list-row">
                        <div>
                          <div className="list-title">{step.step_name}</div>
                          <div className="small-muted">
                            {step.step_type} • {step.step_id}
                          </div>
                        </div>
                        <StatusBadge status={step.status} />
                      </div>

                      <div className="timeline-meta">
                        <span className="meta-pill">
                          Attempt {step.attempt_number}/{step.max_attempts}
                        </span>
                        <span className="meta-pill">
                          Started: {step.started_at || "-"}
                        </span>
                        <span className="meta-pill">
                          Completed: {step.completed_at || "-"}
                        </span>
                      </div>

                      {step.error_message ? (
                        <div className="error-box">{step.error_message}</div>
                      ) : null}

                      {step.input_data ? (
                        <div className="json-box">
                          {JSON.stringify(step.input_data, null, 2)}
                        </div>
                      ) : null}

                      {step.output_data ? (
                        <div className="json-box">
                          {JSON.stringify(step.output_data, null, 2)}
                        </div>
                      ) : null}
                    </div>
                  </div>
                ))}
              </div>
            )}
          </section>
        </>
      ) : null}
    </AppShell>
  );
}

function dotClass(status: string) {
  const normalized = status.toLowerCase();
  if (normalized.includes("completed") || normalized.includes("approved")) return "success";
  if (normalized.includes("failed") || normalized.includes("rejected") || normalized.includes("cancelled")) return "error";
  return "pending";
}

function StatusBadge({ status }: { status: string }) {
  const normalized = status.toLowerCase();
  let cls = "badge-pill";
  if (normalized.includes("pending") || normalized.includes("waiting") || normalized.includes("running")) cls += " badge-pending";
  else if (normalized.includes("approved") || normalized.includes("completed")) cls += " badge-approved";
  else if (
    normalized.includes("rejected") ||
    normalized.includes("failed") ||
    normalized.includes("cancelled")
  ) cls += " badge-rejected";

  return <span className={cls}>{status}</span>;
}
