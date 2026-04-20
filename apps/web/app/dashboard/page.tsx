"use client";

import { useEffect, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import { fetchWithAuth } from "@/lib/api";

type SummaryResponse = {
  active_workflow_definitions: number;
  workflow_runs_by_status: Record<string, number>;
  pending_approvals: number;
  recent_runs: Array<{
    id: string;
    status: string;
    current_step_id: string | null;
    status_message: string | null;
    context: Record<string, unknown>;
    created_at: string;
  }>;
  recent_approvals: Array<{
    id: string;
    status: string;
    prompt_message: string;
    context_snapshot: Record<string, unknown> | null;
    created_at: string;
  }>;
};

export default function DashboardPage() {
  return (
    <AuthGuard>
      <DashboardContent />
    </AuthGuard>
  );
}

function DashboardContent() {
  const [data, setData] = useState<SummaryResponse | null>(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    fetchWithAuth<SummaryResponse>("/dashboard/summary", token)
      .then(setData)
      .catch((err) =>
        setError(err instanceof Error ? err.message : "Failed to load summary")
      )
      .finally(() => setLoading(false));
  }, []);

  return (
    <AppShell
      title="Operations Summary"
      subtitle="High-level overview for workflow health, approval load, and execution activity."
    >
      {loading ? <div className="loading-text">Loading summary...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {data ? (
        <>
          <div className="grid-3">
            <MetricCard title="Active Definitions" value={String(data.active_workflow_definitions)} />
            <MetricCard title="Pending Approvals" value={String(data.pending_approvals)} />
            <MetricCard title="Known Run States" value={String(Object.keys(data.workflow_runs_by_status).length)} />
          </div>

          <section className="card section">
            <h2 className="section-title">Workflow Runs by Status</h2>
            <div className="status-grid">
              {Object.entries(data.workflow_runs_by_status).map(([key, value]) => (
                <div key={key} className="status-card">
                  <div className="status-name">{key}</div>
                  <div className="status-value">{value}</div>
                </div>
              ))}
            </div>
          </section>

          <section className="two-col">
            <div className="card section">
              <h2 className="section-title">Recent Runs</h2>
              <div className="list-stack">
                {data.recent_runs.map((run) => (
                  <div key={run.id} className="list-card">
                    <div className="list-row">
                      <div className="list-title">
                        {(run.context?.request_id as string) || run.id}
                      </div>
                      <StatusBadge status={run.status} />
                    </div>
                    <div className="list-sub">{run.status_message || "-"}</div>
                  </div>
                ))}
              </div>
            </div>

            <div className="card section">
              <h2 className="section-title">Recent Approvals</h2>
              <div className="list-stack">
                {data.recent_approvals.map((approval) => (
                  <div key={approval.id} className="list-card">
                    <div className="list-row">
                      <div className="list-title">
                        {(approval.context_snapshot?.request_id as string) || approval.id}
                      </div>
                      <StatusBadge status={approval.status} />
                    </div>
                    <div className="list-sub">{approval.prompt_message}</div>
                  </div>
                ))}
              </div>
            </div>
          </section>
        </>
      ) : null}
    </AppShell>
  );
}

function MetricCard({ title, value }: { title: string; value: string }) {
  return (
    <div className="card metric-card">
      <div className="metric-label">{title}</div>
      <div className="metric-value">{value}</div>
    </div>
  );
}

function StatusBadge({ status }: { status: string }) {
  const normalized = status.toLowerCase();
  let cls = "badge-pill";
  if (normalized.includes("pending") || normalized.includes("waiting")) cls += " badge-pending";
  else if (normalized.includes("approved") || normalized.includes("completed")) cls += " badge-approved";
  else if (
    normalized.includes("rejected") ||
    normalized.includes("failed") ||
    normalized.includes("cancelled")
  ) cls += " badge-rejected";

  return <span className={cls}>{status}</span>;
}
