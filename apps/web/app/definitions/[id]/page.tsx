"use client";

import Link from "next/link";
import { useParams } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import DagViewer from "@/components/DagViewer";
import { fetchWithAuth, postWithAuth, WorkflowDefinition } from "@/lib/api";

type RunItem = {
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

type RunsResponse = {
  items: RunItem[];
  total: number;
  page: number;
  page_size: number;
  pages: number;
};

type StepNode = {
  id?: string;
  name?: string;
  type?: string;
  on_success?: string | null;
  on_failure?: string | null;
  on_approve?: string | null;
  on_reject?: string | null;
};

export default function DefinitionDetailPage() {
  return (
    <AuthGuard>
      <DefinitionDetailContent />
    </AuthGuard>
  );
}

function DefinitionDetailContent() {
  const params = useParams();
  const id = params.id as string;

  const [data, setData] = useState<WorkflowDefinition | null>(null);
  const [runs, setRuns] = useState<RunItem[]>([]);
  const [runsTotal, setRunsTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [runsLoading, setRunsLoading] = useState(true);
  const [error, setError] = useState("");
  const [copied, setCopied] = useState("");
  const [updating, setUpdating] = useState(false);

  async function loadDefinition() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      const res = await fetchWithAuth<WorkflowDefinition>(`/workflows/definitions/${id}`, token);
      setData(res);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to load definition");
    } finally {
      setLoading(false);
    }
  }

  async function loadRuns() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setRunsLoading(true);

    try {
      const res = await fetchWithAuth<RunsResponse>(
        `/workflows/runs?definition_id=${id}&page=1&page_size=6`,
        token
      );
      setRuns(res.items);
      setRunsTotal(res.total);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to load definition runs");
    } finally {
      setRunsLoading(false);
    }
  }

  useEffect(() => {
    if (id) {
      loadDefinition();
      loadRuns();
    }
  }, [id]);

  async function copyText(label: string, value: string) {
    await navigator.clipboard.writeText(value);
    setCopied(label);
    setTimeout(() => setCopied(""), 1200);
  }

  async function toggleDefinition() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token || !data) return;

    setUpdating(true);
    setError("");

    try {
      const action = data.is_active ? "deactivate" : "activate";
      await postWithAuth(`/workflows/definitions/${data.id}/${action}`, token);
      await loadDefinition();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to update definition state");
    } finally {
      setUpdating(false);
    }
  }

  const runStats = useMemo(() => {
    const stats: Record<string, number> = {};
    for (const run of runs) {
      stats[run.status] = (stats[run.status] || 0) + 1;
    }
    return stats;
  }, [runs]);

  const parsedDefinition = useMemo(() => {
    const raw = data?.definition as { entry_point?: string; steps?: StepNode[] } | undefined;
    return {
      entryPoint: raw?.entry_point,
      steps: raw?.steps || [],
    };
  }, [data]);

  return (
    <AppShell
      title="Definition Details"
      subtitle="Detailed view of a workflow template, including metadata, orchestration structure, and recent execution activity."
    >
      <div className="toolbar">
        <Link href="/definitions" className="button button-secondary">
          Back to Definitions
        </Link>

        <div className="action-row">
          <Link href="/definitions/new" className="button button-secondary">
            New Definition
          </Link>
          <Link href={`/definitions/${id}/clone`} className="button button-secondary">
            Clone Definition
          </Link>
          <Link href={`/trigger?definition_id=${id}`} className="button button-primary">
            Trigger This Definition
          </Link>
          <button className="button button-secondary" disabled={updating} onClick={toggleDefinition}>
            {updating ? "Updating..." : data?.is_active ? "Deactivate" : "Activate"}
          </button>
        </div>
      </div>

      {copied ? <div className="success-box">Copied: {copied}</div> : null}
      {loading ? <div className="loading-text">Loading definition details...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {data ? (
        <>
          <div className="info-grid">
            <div className="card info-card">
              <div className="info-label">Name</div>
              <div className="info-value">{data.name}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Status</div>
              <div className="info-value">
                <StatusBadge status={data.is_active ? "ACTIVE" : "INACTIVE"} />
              </div>
            </div>

            <div className="card info-card">
              <div className="info-label">Slug</div>
              <div className="info-value">{data.slug}</div>
              <div className="inline-actions">
                <button
                  className="button button-secondary button-small"
                  onClick={() => copyText("slug", data.slug)}
                >
                  Copy Slug
                </button>
              </div>
            </div>

            <div className="card info-card">
              <div className="info-label">Version</div>
              <div className="info-value">{data.version}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Definition ID</div>
              <div className="info-value log-code">{data.id}</div>
              <div className="inline-actions">
                <button
                  className="button button-secondary button-small"
                  onClick={() => copyText("definition id", data.id)}
                >
                  Copy ID
                </button>
              </div>
            </div>

            <div className="card info-card">
              <div className="info-label">Created By</div>
              <div className="info-value log-code">{data.created_by || "-"}</div>
            </div>
          </div>

          <section className="card section">
            <h2 className="section-title">Description</h2>
            <div className="list-sub">{data.description || "-"}</div>

            {data.tags && data.tags.length > 0 ? (
              <div className="tags-row">
                {data.tags.map((tag) => (
                  <span key={tag} className="tag-chip">
                    {tag}
                  </span>
                ))}
              </div>
            ) : null}
          </section>

          <section className="card section">
            <h2 className="section-title">Workflow Graph</h2>
            <DagViewer
              entryPoint={parsedDefinition.entryPoint}
              steps={parsedDefinition.steps}
            />
          </section>

          <section className="card section">
            <div className="list-row">
              <h2 className="section-title" style={{ marginBottom: 0 }}>Recent Runs for This Definition</h2>
              <div className="small-muted">Total runs: {runsTotal}</div>
            </div>

            {!runsLoading && runs.length > 0 ? (
              <div className="kpi-strip">
                {Object.entries(runStats).map(([key, value]) => (
                  <span key={key} className="kpi-pill">
                    {key}: {value}
                  </span>
                ))}
              </div>
            ) : null}

            {runsLoading ? (
              <div className="loading-text">Loading recent runs...</div>
            ) : runs.length === 0 ? (
              <div className="empty-state">No runs found for this definition yet.</div>
            ) : (
              <div className="list-stack" style={{ marginTop: 16 }}>
                {runs.map((run) => (
                  <div key={run.id} className="list-card">
                    <div className="list-row">
                      <div>
                        <div className="list-title">
                          {(run.context?.request_id as string) || run.id}
                        </div>
                        <div className="small-muted">Run ID: {run.id}</div>
                      </div>
                      <StatusBadge status={run.status} />
                    </div>

                    <div className="small-muted">
                      Current step: {run.current_step_id || "-"}
                    </div>
                    <div className="small-muted">
                      Status message: {run.status_message || "-"}
                    </div>

                    <div className="action-row">
                      <Link href={`/runs/${run.id}`} className="button button-primary">
                        Open Run
                      </Link>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </section>

          <section className="card section">
            <h2 className="section-title">Definition JSON</h2>
            <div className="json-box">{JSON.stringify(data.definition, null, 2)}</div>
          </section>
        </>
      ) : null}
    </AppShell>
  );
}

function StatusBadge({ status }: { status: string }) {
  const normalized = status.toLowerCase();
  let cls = "badge-pill";
  if (normalized.includes("active") || normalized.includes("approved") || normalized.includes("completed")) {
    cls += " badge-approved";
  } else if (normalized.includes("inactive") || normalized.includes("failed") || normalized.includes("cancelled")) {
    cls += " badge-rejected";
  } else {
    cls += " badge-pending";
  }

  return <span className={cls}>{status}</span>;
}
