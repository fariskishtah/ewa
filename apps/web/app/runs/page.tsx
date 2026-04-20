"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import Pagination from "@/components/Pagination";
import { useToast } from "@/components/ToastProvider";
import { fetchWithAuth, postWithAuth } from "@/lib/api";
import { downloadCsv, downloadJson } from "@/lib/download";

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

export default function RunsPage() {
  return (
    <AuthGuard>
      <RunsContent />
    </AuthGuard>
  );
}

function RunsContent() {
  const { pushToast } = useToast();
  const router = useRouter();
  const searchParams = useSearchParams();

  const [data, setData] = useState<RunsResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  const [statusFilter, setStatusFilter] = useState(searchParams.get("status") || "");
  const [definitionFilter, setDefinitionFilter] = useState(searchParams.get("definition_id") || "");
  const [triggeredByFilter, setTriggeredByFilter] = useState(searchParams.get("triggered_by") || "");
  const [page, setPage] = useState(Number(searchParams.get("page") || "1"));

  const queryString = useMemo(() => {
    const params = new URLSearchParams();
    if (statusFilter) params.set("status", statusFilter);
    if (definitionFilter.trim()) params.set("definition_id", definitionFilter.trim());
    if (triggeredByFilter.trim()) params.set("triggered_by", triggeredByFilter.trim());
    params.set("page", String(page));
    params.set("page_size", "10");
    return params.toString();
  }, [statusFilter, definitionFilter, triggeredByFilter, page]);

  async function loadRuns() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      router.replace(`/runs?${queryString}`);
      const res = await fetchWithAuth<RunsResponse>(`/workflows/runs?${queryString}`, token);
      setData(res);
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to load runs";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    loadRuns();
  }, [queryString]);

  async function runAction(runId: string, action: "resume" | "retry" | "cancel") {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    try {
      await postWithAuth(`/operator/runs/${runId}/${action}`, token);
      pushToast("success", `Run action executed: ${action}`);
      await loadRuns();
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Action failed";
      setError(msg);
      pushToast("error", msg);
    }
  }

  function exportJson() {
    downloadJson(`runs-page-${page}.json`, data?.items || []);
    pushToast("success", "Runs exported as JSON.");
  }

  function exportCsv() {
    const rows =
      data?.items.map((run) => ({
        id: run.id,
        definition_id: run.definition_id,
        status: run.status,
        triggered_by: run.triggered_by,
        request_id: run.context?.request_id,
        source: run.context?.source,
        requested_by: run.context?.requested_by,
        current_step_id: run.current_step_id,
        status_message: run.status_message,
        completed_at: run.completed_at,
        created_at: run.created_at,
        updated_at: run.updated_at,
      })) || [];

    downloadCsv(`runs-page-${page}.csv`, rows);
    pushToast("success", "Runs exported as CSV.");
  }

  function applyFilters() {
    setPage(1);
  }

  return (
    <AppShell
      title="Workflow Runs"
      subtitle="Monitor runtime state, current step position, and operator actions across workflow executions."
    >
      <div className="toolbar">
        <div className="filters-row">
          <select
            className="select"
            value={statusFilter || "ALL"}
            onChange={(e) => setStatusFilter(e.target.value === "ALL" ? "" : e.target.value)}
          >
            <option value="ALL">All statuses</option>
            <option value="PENDING">Pending</option>
            <option value="RUNNING">Running</option>
            <option value="WAITING_APPROVAL">Waiting Approval</option>
            <option value="COMPLETED">Completed</option>
            <option value="FAILED">Failed</option>
            <option value="CANCELLED">Cancelled</option>
          </select>

          <input
            className="input"
            placeholder="Definition ID"
            value={definitionFilter}
            onChange={(e) => setDefinitionFilter(e.target.value)}
          />

          <input
            className="input"
            placeholder="Triggered By user ID"
            value={triggeredByFilter}
            onChange={(e) => setTriggeredByFilter(e.target.value)}
          />
        </div>

        <div className="action-row">
          <button onClick={applyFilters} className="button button-secondary">
            Apply
          </button>
          <button onClick={loadRuns} className="button button-secondary">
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

      {loading ? <div className="loading-text">Loading runs...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {!loading && data && data.items.length === 0 ? (
        <div className="empty-state">No workflow runs found for the selected filter.</div>
      ) : null}

      <div className="list-stack">
        {data?.items.map((run) => {
          const requestId = (run.context?.request_id as string) || run.id;

          return (
            <div key={run.id} className="card section">
              <div className="list-row">
                <div>
                  <div className="list-title">{requestId}</div>
                  <div className="small-muted">Run ID: {run.id}</div>
                </div>
                <StatusBadge status={run.status} />
              </div>

              <div className="small-muted">Current step: {run.current_step_id || "-"}</div>
              <div className="small-muted">Status message: {run.status_message || "-"}</div>
              <div className="small-muted">Definition: {run.definition_id}</div>
              <div className="small-muted">Source: {(run.context?.source as string) || "-"}</div>
              <div className="small-muted">
                Requested by: {(run.context?.requested_by as string) || "-"}
              </div>

              <div className="action-row">
                <Link href={`/runs/${run.id}`} className="button button-primary">
                  View Details
                </Link>
                <button className="button button-secondary" onClick={() => runAction(run.id, "resume")}>
                  Resume
                </button>
                <button className="button button-secondary" onClick={() => runAction(run.id, "retry")}>
                  Retry
                </button>
                <button className="button button-danger" onClick={() => runAction(run.id, "cancel")}>
                  Cancel
                </button>
              </div>
            </div>
          );
        })}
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
  if (normalized.includes("pending") || normalized.includes("waiting")) cls += " badge-pending";
  else if (normalized.includes("approved") || normalized.includes("completed")) cls += " badge-approved";
  else if (
    normalized.includes("rejected") ||
    normalized.includes("failed") ||
    normalized.includes("cancelled")
  ) cls += " badge-rejected";

  return <span className={cls}>{status}</span>;
}
