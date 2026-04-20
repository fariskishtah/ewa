"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import Pagination from "@/components/Pagination";
import { fetchWithAuth, postWithAuth } from "@/lib/api";

type ApprovalItem = {
  id: string;
  run_id: string;
  step_run_id: string;
  status: string;
  required_role: string | null;
  prompt_message: string;
  context_snapshot: Record<string, unknown> | null;
  decided_by: string | null;
  decided_at: string | null;
  decision_note: string | null;
  expires_at: string | null;
  created_at: string;
};

type ApprovalListResponse = {
  items: ApprovalItem[];
  total: number;
  page: number;
  page_size: number;
  pages: number;
};

export default function ApprovalsPage() {
  return (
    <AuthGuard>
      <ApprovalsContent />
    </AuthGuard>
  );
}

function ApprovalsContent() {
  const [data, setData] = useState<ApprovalListResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [notes, setNotes] = useState<Record<string, string>>({});
  const [busyId, setBusyId] = useState("");
  const [statusFilter, setStatusFilter] = useState("PENDING");
  const [page, setPage] = useState(1);

  async function loadApprovals(targetPage = page) {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      const query =
        statusFilter && statusFilter !== "ALL"
          ? `/approvals?status=${statusFilter}&page=${targetPage}&page_size=10`
          : `/approvals?page=${targetPage}&page_size=10`;

      const res = await fetchWithAuth<ApprovalListResponse>(query, token);
      setData(res);
      setPage(targetPage);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to load approvals");
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    setPage(1);
    loadApprovals(1);
  }, [statusFilter]);

  async function decide(approvalId: string, decision: "APPROVED" | "REJECTED") {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setBusyId(approvalId);
    setError("");

    try {
      await postWithAuth(`/approvals/${approvalId}/decision`, token, {
        decision,
        note: notes[approvalId] || "",
      });
      await loadApprovals(page);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Decision failed");
    } finally {
      setBusyId("");
    }
  }

  return (
    <AppShell
      title="Approval Center"
      subtitle="Review requests, inspect execution context, and issue final approval decisions."
    >
      <div className="toolbar">
        <div className="filters-row">
          <select
            className="select"
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
          >
            <option value="ALL">All statuses</option>
            <option value="PENDING">Pending</option>
            <option value="APPROVED">Approved</option>
            <option value="REJECTED">Rejected</option>
          </select>
        </div>

        <button onClick={() => loadApprovals(page)} className="button button-secondary">
          Refresh
        </button>
      </div>

      {loading ? <div className="loading-text">Loading approvals...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {!loading && data && data.items.length === 0 ? (
        <div className="empty-state">No approvals found for the selected filter.</div>
      ) : null}

      <div className="list-stack">
        {data?.items.map((approval) => {
          const requestId =
            (approval.context_snapshot?.request_id as string) || approval.id;
          const isPending = approval.status === "PENDING";
          const isBusy = busyId === approval.id;

          return (
            <div key={approval.id} className="card section">
              <div className="list-row">
                <div>
                  <div className="list-title">{requestId}</div>
                  <div className="small-muted">
                    Run ID: {approval.run_id} • <Link href={`/runs/${approval.run_id}`}>Open Run</Link>
                  </div>
                </div>
                <StatusBadge status={approval.status} />
              </div>

              <div className="list-sub" style={{ marginTop: 12 }}>
                {approval.prompt_message}
              </div>

              <div className="small-muted">
                Required role: {approval.required_role || "-"}
              </div>
              <div className="small-muted">
                Requested by: {(approval.context_snapshot?.requested_by as string) || "-"}
              </div>
              <div className="small-muted">
                Source: {(approval.context_snapshot?.source as string) || "-"}
              </div>
              <div className="small-muted">
                Expires at: {approval.expires_at || "-"}
              </div>

              {isPending ? (
                <>
                  <div style={{ marginTop: 14 }}>
                    <label className="field-label">Decision note</label>
                    <textarea
                      className="textarea"
                      value={notes[approval.id] || ""}
                      onChange={(e) =>
                        setNotes((prev) => ({
                          ...prev,
                          [approval.id]: e.target.value,
                        }))
                      }
                      placeholder="Optional note for this approval"
                    />
                  </div>

                  <div className="action-row">
                    <button
                      className="button button-primary"
                      disabled={isBusy}
                      onClick={() => decide(approval.id, "APPROVED")}
                    >
                      {isBusy ? "Working..." : "Approve"}
                    </button>

                    <button
                      className="button button-danger"
                      disabled={isBusy}
                      onClick={() => decide(approval.id, "REJECTED")}
                    >
                      {isBusy ? "Working..." : "Reject"}
                    </button>
                  </div>
                </>
              ) : (
                <div className="small-muted" style={{ marginTop: 14 }}>
                  Decision note: {approval.decision_note || "-"}
                </div>
              )}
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
          onPrev={() => loadApprovals(page - 1)}
          onNext={() => loadApprovals(page + 1)}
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
