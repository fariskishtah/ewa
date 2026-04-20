"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import { useToast } from "@/components/ToastProvider";
import { fetchWithAuth, postWithAuth, WorkflowDefinition } from "@/lib/api";
import { downloadCsv, downloadJson } from "@/lib/download";

export default function DefinitionsPage() {
  return (
    <AuthGuard>
      <DefinitionsContent />
    </AuthGuard>
  );
}

function DefinitionsContent() {
  const { pushToast } = useToast();
  const [data, setData] = useState<WorkflowDefinition[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [busyId, setBusyId] = useState("");

  async function loadDefinitions() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      const res = await fetchWithAuth<WorkflowDefinition[]>("/workflows/definitions", token);
      setData(res);
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to load definitions";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    loadDefinitions();
  }, []);

  async function toggleDefinition(definition: WorkflowDefinition) {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setBusyId(definition.id);
    setError("");

    try {
      const action = definition.is_active ? "deactivate" : "activate";
      await postWithAuth(`/workflows/definitions/${definition.id}/${action}`, token);
      pushToast("success", `Definition ${action}d successfully.`);
      await loadDefinitions();
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to update definition state";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setBusyId("");
    }
  }

  function exportJson() {
    downloadJson("definitions.json", data);
    pushToast("success", "Definitions exported as JSON.");
  }

  function exportCsv() {
    const rows = data.map((definition) => ({
      id: definition.id,
      name: definition.name,
      slug: definition.slug,
      description: definition.description,
      version: definition.version,
      is_active: definition.is_active,
      created_by: definition.created_by,
      tags: definition.tags,
      created_at: definition.created_at,
      updated_at: definition.updated_at,
    }));
    downloadCsv("definitions.csv", rows);
    pushToast("success", "Definitions exported as CSV.");
  }

  return (
    <AppShell
      title="Workflow Definitions"
      subtitle="Catalog of active workflow templates, slugs, versions, and reusable orchestration patterns."
    >
      <div className="toolbar">
        <div className="small-muted">
          Total definitions: {data.length}
        </div>

        <div className="action-row">
          <Link href="/definitions/new" className="button button-primary">
            New Definition
          </Link>
          <button onClick={loadDefinitions} className="button button-secondary">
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

      {loading ? <div className="loading-text">Loading workflow definitions...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {!loading && data.length === 0 ? (
        <div className="empty-state">No workflow definitions found.</div>
      ) : null}

      <div className="list-stack">
        {data.map((definition) => (
          <div key={definition.id} className="card section">
            <div className="list-row">
              <div>
                <div className="list-title">{definition.name}</div>
                <div className="small-muted">Slug: {definition.slug}</div>
              </div>
              <StatusBadge status={definition.is_active ? "ACTIVE" : "INACTIVE"} />
            </div>

            <div className="small-muted">Version: {definition.version}</div>
            <div className="small-muted">Description: {definition.description || "-"}</div>
            <div className="small-muted">Created at: {definition.created_at}</div>
            <div className="small-muted">Updated at: {definition.updated_at}</div>

            {definition.tags && definition.tags.length > 0 ? (
              <div className="tags-row">
                {definition.tags.map((tag) => (
                  <span key={tag} className="tag-chip">
                    {tag}
                  </span>
                ))}
              </div>
            ) : null}

            <div className="action-row">
              <Link href={`/definitions/${definition.id}`} className="button button-primary">
                View Details
              </Link>

              <Link
                href={`/trigger?definition_id=${definition.id}`}
                className="button button-secondary"
              >
                Trigger This Definition
              </Link>

              <button
                className="button button-secondary"
                disabled={busyId === definition.id}
                onClick={() => toggleDefinition(definition)}
              >
                {busyId === definition.id
                  ? "Updating..."
                  : definition.is_active
                  ? "Deactivate"
                  : "Activate"}
              </button>
            </div>
          </div>
        ))}
      </div>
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
