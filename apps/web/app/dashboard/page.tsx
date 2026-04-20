"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import { useToast } from "@/components/ToastProvider";
import { fetchWithAuth } from "@/lib/api";

type RecentRun = {
  id: string;
  definition_id: string;
  status: string;
  request_id: string | null;
  status_message: string | null;
  current_step_id: string | null;
  created_at: string | null;
  updated_at: string | null;
  completed_at: string | null;
};

type RecentApproval = {
  id: string;
  run_id: string;
  step_run_id: string;
  status: string;
  required_role: string;
  prompt_message: string | null;
  decision_note: string | null;
  expires_at: string | null;
  created_at: string | null;
};

type DashboardSummary = {
  users_total: number;
  definitions_total: number;
  active_definitions: number;
  runs_total: number;
  approvals_total: number;
  pending_approvals: number;
  known_run_states: number;
  audit_total: number;
  workflow_runs_by_status: Record<string, number>;
  recent_runs: RecentRun[];
  recent_approvals: RecentApproval[];
};

export default function DashboardPage() {
  return (
    <AuthGuard>
      <DashboardContent />
    </AuthGuard>
  );
}

function DashboardContent() {
  const { pushToast } = useToast();
  const [data, setData] = useState<DashboardSummary | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  async function loadSummary() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      const res = await fetchWithAuth<DashboardSummary>("/dashboard/summary", token);
      setData(res);
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to load dashboard summary";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    loadSummary();
  }, []);

  const statusEntries = useMemo(
    () => Object.entries(data?.workflow_runs_by_status || {}),
    [data]
  );

  return (
    <AppShell
      title="Operations Summary"
      subtitle="High-level overview for workflow health, approval load, and execution activity."
    >
      <div className="toolbar">
        <div className="small-muted">Live admin overview</div>

        <div className="action-row">
          <button onClick={loadSummary} className="button button-secondary">
            Refresh
          </button>
          <Link href="/trigger" className="button button-primary">
            Trigger Workflow
          </Link>
        </div>
      </div>

      {loading ? <div className="loading-text">Loading dashboard...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {data ? (
        <>
          <div className="info-grid">
            <MetricCard title="Active Definitions" value={String(data.active_definitions ?? 0)} />
            <MetricCard title="Pending Approvals" value={String(data.pending_approvals ?? 0)} />
            <MetricCard title="Known Run States" value={String(data.known_run_states ?? 0)} />
            <MetricCard title="Total Runs" value={String(data.runs_total ?? 0)} />
            <MetricCard title="Total Definitions" value={String(data.definitions_total ?? 0)} />
            <MetricCard title="Total Audit Events" value={String(data.audit_total ?? 0)} />
          </div>

          <section className="card section">
            <div className="list-row">
              <h2 className="section-title" style={{ marginBottom: 0 }}>
                Workflow Runs by Status
              </h2>
              <Link href="/runs" className="button button-secondary button-small">
                Open Runs
              </Link>
            </div>

            {statusEntries.length === 0 ? (
              <div className="empty-state">No run status data available.</div>
            ) : (
              <div className="kpi-strip">
                {statusEntries.map(([status, count]) => (
                  <span key={status} className="kpi-pill">
                    {status}: {count}
                  </span>
                ))}
              </div>
            )}
          </section>

          <section className="card section">
            <div className="list-row">
              <h2 className="section-title" style={{ marginBottom: 0 }}>
                Recent Runs
              </h2>
              <Link href="/runs" className="button button-secondary button-small">
                View All
              </Link>
            </div>

            {!data.recent_runs?.length ? (
              <div className="empty-state">No recent runs found.</div>
            ) : (
              <div className="list-stack">
                {data.recent_runs.map((run) => (
                  <div key={run.id} className="list-card">
                    <div className="list-row">
                      <div>
                        <div className="list-title">{run.request_id || run.id}</div>
                        <div className="small-muted">Run ID: {run.id}</div>
                      </div>
                      <StatusBadge status={run.status} />
                    </div>

                    <div className="small-muted">Current step: {run.current_step_id || "-"}</div>
                    <div className="small-muted">Message: {run.status_message || "-"}</div>

                    <div className="action-row">
                      <Link href={`/runs/${run.id}`} className="button button-primary button-small">
                        Open Run
                      </Link>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </section>

          <section className="card section">
            <div className="list-row">
              <h2 className="section-title" style={{ marginBottom: 0 }}>
                Recent Approvals
              </h2>
              <Link href="/approvals" className="button button-secondary button-small">
                View All
              </Link>
            </div>

            {!data.recent_approvals?.length ? (
              <div className="empty-state">No recent approvals found.</div>
            ) : (
              <div className="list-stack">
                {data.recent_approvals.map((approval) => (
                  <div key={approval.id} className="list-card">
                    <div className="list-row">
                      <div>
                        <div className="list-title">{approval.prompt_message || approval.id}</div>
                        <div className="small-muted">Run ID: {approval.run_id}</div>
                      </div>
                      <StatusBadge status={approval.status} />
                    </div>

                    <div className="small-muted">Required role: {approval.required_role}</div>
                    <div className="small-muted">Decision note: {approval.decision_note || "-"}</div>

                    <div className="action-row">
                      <Link href="/approvals" className="button button-primary button-small">
                        Open Approvals
                      </Link>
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

function MetricCard({ title, value }: { title: string; value: string }) {
  return (
    <div className="card info-card">
      <div className="info-label">{title}</div>
      <div className="info-value">{value}</div>
    </div>
  );
}

function StatusBadge({ status }: { status: string }) {
  const normalized = status.toLowerCase();
  let cls = "badge-pill";
  if (
    normalized.includes("pending") ||
    normalized.includes("waiting") ||
    normalized.includes("running")
  ) {
    cls += " badge-pending";
  } else if (
    normalized.includes("approved") ||
    normalized.includes("completed") ||
    normalized.includes("active")
  ) {
    cls += " badge-approved";
  } else if (
    normalized.includes("rejected") ||
    normalized.includes("failed") ||
    normalized.includes("cancelled") ||
    normalized.includes("inactive")
  ) {
    cls += " badge-rejected";
  }

  return <span className={cls}>{status}</span>;
}
