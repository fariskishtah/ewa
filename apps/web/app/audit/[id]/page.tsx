"use client";

import Link from "next/link";
import { useParams } from "next/navigation";
import { useEffect, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import { fetchWithAuth } from "@/lib/api";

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

export default function AuditDetailPage() {
  return (
    <AuthGuard>
      <AuditDetailContent />
    </AuthGuard>
  );
}

function AuditDetailContent() {
  const params = useParams();
  const id = params.id as string;

  const [data, setData] = useState<AuditItem | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  async function loadAuditDetail() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      const res = await fetchWithAuth<AuditItem>(`/audit/logs/${id}`, token);
      setData(res);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to load audit detail");
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    if (id) loadAuditDetail();
  }, [id]);

  return (
    <AppShell
      title="Audit Log Detail"
      subtitle="Detailed forensic view of a single immutable audit event."
    >
      <div className="toolbar">
        <Link href="/audit" className="button button-secondary">
          Back to Audit Logs
        </Link>

        {data?.run_id ? (
          <Link href={`/runs/${data.run_id}`} className="button button-primary">
            Open Related Run
          </Link>
        ) : null}
      </div>

      {loading ? <div className="loading-text">Loading audit detail...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {data ? (
        <>
          <div className="info-grid">
            <div className="card info-card">
              <div className="info-label">Action</div>
              <div className="info-value">{data.action}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Entity Type</div>
              <div className="info-value">{data.entity_type}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Entity ID</div>
              <div className="info-value log-code">{data.entity_id || "-"}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Run ID</div>
              <div className="info-value log-code">{data.run_id || "-"}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Actor Email</div>
              <div className="info-value">{data.actor_email || "-"}</div>
            </div>

            <div className="card info-card">
              <div className="info-label">Actor ID</div>
              <div className="info-value log-code">{data.actor_id || "-"}</div>
            </div>
          </div>

          <section className="card section">
            <h2 className="section-title">Before State</h2>
            <div className="json-box">
              {data.before_state ? JSON.stringify(data.before_state, null, 2) : "-"}
            </div>
          </section>

          <section className="card section">
            <h2 className="section-title">After State</h2>
            <div className="json-box">
              {data.after_state ? JSON.stringify(data.after_state, null, 2) : "-"}
            </div>
          </section>

          <section className="card section">
            <h2 className="section-title">Metadata</h2>
            <div className="json-box">
              {data.metadata_json ? JSON.stringify(data.metadata_json, null, 2) : "-"}
            </div>
          </section>
        </>
      ) : null}
    </AppShell>
  );
}
