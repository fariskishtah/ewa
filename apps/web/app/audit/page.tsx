"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import Pagination from "@/components/Pagination";
import { useToast } from "@/components/ToastProvider";
import { fetchWithAuth } from "@/lib/api";
import { downloadCsv, downloadJson } from "@/lib/download";

type AuditItem = {
  id: string;
  action: string;
  entity_type: string;
  entity_id: string | null;
  actor_id: string | null;
  actor_email: string | null;
  before_state: Record<string, unknown> | null;
  after_state: Record<string, unknown> | null;
  metadata_json: Record<string, unknown> | null;
  run_id: string | null;
  created_at: string;
  updated_at: string;
};

type AuditResponse = {
  items: AuditItem[];
  total: number;
  page: number;
  page_size: number;
  pages: number;
};

export default function AuditPage() {
  return (
    <AuthGuard>
      <AuditContent />
    </AuthGuard>
  );
}

function AuditContent() {
  const { pushToast } = useToast();
  const router = useRouter();
  const searchParams = useSearchParams();

  const [data, setData] = useState<AuditResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  const [actionFilter, setActionFilter] = useState(searchParams.get("action") || "");
  const [runIdFilter, setRunIdFilter] = useState(searchParams.get("run_id") || "");
  const [actorEmailFilter, setActorEmailFilter] = useState(searchParams.get("actor_email") || "");
  const [entityTypeFilter, setEntityTypeFilter] = useState(searchParams.get("entity_type") || "");
  const [page, setPage] = useState(Number(searchParams.get("page") || "1"));

  const queryString = useMemo(() => {
    const params = new URLSearchParams();
    if (actionFilter) params.set("action", actionFilter);
    if (runIdFilter.trim()) params.set("run_id", runIdFilter.trim());
    if (actorEmailFilter.trim()) params.set("actor_email", actorEmailFilter.trim());
    if (entityTypeFilter.trim()) params.set("entity_type", entityTypeFilter.trim());
    params.set("page", String(page));
    params.set("page_size", "10");
    return params.toString();
  }, [actionFilter, runIdFilter, actorEmailFilter, entityTypeFilter, page]);

  async function loadAudit() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      router.replace(`/audit?${queryString}`);
      const res = await fetchWithAuth<AuditResponse>(`/audit/logs?${queryString}`, token);
      setData(res);
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to load audit logs";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    loadAudit();
  }, [queryString]);

  function exportJson() {
    downloadJson(`audit-page-${page}.json`, data?.items || []);
    pushToast("success", "Audit logs exported as JSON.");
  }

  function exportCsv() {
    const rows =
      data?.items.map((log) => ({
        id: log.id,
        action: log.action,
        entity_type: log.entity_type,
        entity_id: log.entity_id,
        actor_id: log.actor_id,
        actor_email: log.actor_email,
        run_id: log.run_id,
        created_at: log.created_at,
        updated_at: log.updated_at,
        before_state: log.before_state,
        after_state: log.after_state,
        metadata_json: log.metadata_json,
      })) || [];

    downloadCsv(`audit-page-${page}.csv`, rows);
    pushToast("success", "Audit logs exported as CSV.");
  }

  function applyFilters() {
    setPage(1);
  }

  return (
    <AppShell
      title="Audit Logs"
      subtitle="Immutable activity trail for workflow state changes, approvals, operator actions, and execution events."
    >
      <div className="toolbar">
        <div className="filters-row">
          <select
            className="select"
            value={actionFilter || "ALL"}
            onChange={(e) => setActionFilter(e.target.value === "ALL" ? "" : e.target.value)}
          >
            <option value="ALL">All actions</option>
            <option value="WORKFLOW_COMPLETED">Workflow Completed</option>
            <option value="WORKFLOW_FAILED">Workflow Failed</option>
            <option value="WORKFLOW_CANCELLED">Workflow Cancelled</option>
            <option value="STEP_STARTED">Step Started</option>
            <option value="STEP_COMPLETED">Step Completed</option>
            <option value="STEP_FAILED">Step Failed</option>
            <option value="STEP_RETRIED">Step Retried</option>
            <option value="APPROVAL_REQUESTED">Approval Requested</option>
            <option value="APPROVAL_DECIDED">Approval Decided</option>
          </select>

          <input
            className="input"
            placeholder="Run ID"
            value={runIdFilter}
            onChange={(e) => setRunIdFilter(e.target.value)}
          />

          <input
            className="input"
            placeholder="Actor Email"
            value={actorEmailFilter}
            onChange={(e) => setActorEmailFilter(e.target.value)}
          />

          <input
            className="input"
            placeholder="Entity Type"
            value={entityTypeFilter}
            onChange={(e) => setEntityTypeFilter(e.target.value)}
          />
        </div>

        <div className="action-row">
          <button onClick={applyFilters} className="button button-secondary">
            Apply
          </button>
          <button onClick={loadAudit} className="button button-secondary">
            Refresh
          </button>
          <button onClick={exportJson} className="button button-secondary">
            Export JSON
          </button>
          <button onClick={exportCsv} className="button button-secondary">
            Export CSV
          </button>
        </div>
      </div>

      {loading ? <div className="loading-text">Loading audit logs...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {!loading && data && data.items.length === 0 ? (
        <div className="empty-state">No audit logs found for the selected filters.</div>
      ) : null}

      <div className="list-stack">
        {data?.items.map((log) => (
          <div key={log.id} className="card section">
            <div className="list-row">
              <div>
                <div className="list-title">{log.action}</div>
                <div className="small-muted">
                  Entity: {log.entity_type} {log.entity_id ? `• ${log.entity_id}` : ""}
                </div>
              </div>
              <StatusBadge status={log.action} />
            </div>

            <div className="small-muted">
              Run ID: {log.run_id || "-"}{" "}
              {log.run_id ? <>• <Link href={`/runs/${log.run_id}`}>Open Run</Link></> : null}
            </div>
            <div className="small-muted">Actor: {log.actor_email || log.actor_id || "-"}</div>
            <div className="small-muted">Created: {log.created_at}</div>

            {log.after_state ? (
              <div className="json-box">
                {JSON.stringify(log.after_state, null, 2)}
              </div>
            ) : null}

            <div className="action-row">
              <Link href={`/audit/${log.id}`} className="button button-primary">
                View Details
              </Link>
            </div>
          </div>
        ))}
      </div>

      {data ? (
        <Pagination
          page={data.page}
          pages={data.pages}
          total={data.total}
          pageSize={data.page_size}
          onPrev={() => setPage((p) => Math.max(1, p - 1))}
          onNext={() => setPage((p) => p + 1)}
        />
      ) : null}
    </AppShell>
  );
}

function StatusBadge({ status }: { status: string }) {
  const normalized = status.toLowerCase();
  let cls = "badge-pill";
  if (normalized.includes("requested") || normalized.includes("started")) cls += " badge-pending";
  else if (normalized.includes("completed") || normalized.includes("approved")) cls += " badge-approved";
  else if (
    normalized.includes("rejected") ||
    normalized.includes("failed") ||
    normalized.includes("cancelled")
  ) cls += " badge-rejected";

  return <span className={cls}>{status}</span>;
}
