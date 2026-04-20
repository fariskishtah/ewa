"use client";

import Link from "next/link";
import { useParams, useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import { fetchWithAuth, postWithAuth, WorkflowDefinition } from "@/lib/api";

export default function CloneDefinitionPage() {
  return (
    <AuthGuard>
      <CloneDefinitionContent />
    </AuthGuard>
  );
}

function CloneDefinitionContent() {
  const params = useParams();
  const router = useRouter();
  const id = params.id as string;

  const [source, setSource] = useState<WorkflowDefinition | null>(null);
  const [name, setName] = useState("");
  const [slug, setSlug] = useState("");
  const [description, setDescription] = useState("");
  const [tags, setTags] = useState("");
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  async function loadSource() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      const res = await fetchWithAuth<WorkflowDefinition>(`/workflows/definitions/${id}`, token);
      setSource(res);
      setName(`${res.name} Copy`);
      setSlug(`${res.slug}-v${(res.version || 1) + 1}`);
      setDescription(res.description || "");
      setTags((res.tags || []).join(", "));
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to load source definition");
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    if (id) loadSource();
  }, [id]);

  async function submitClone() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setSubmitting(true);
    setError("");
    setSuccess("");

    try {
      const res = await postWithAuth<{ id: string; slug: string }>(
        `/workflows/definitions/${id}/clone`,
        token,
        {
          name,
          slug,
          description,
          tags: tags
            .split(",")
            .map((x) => x.trim())
            .filter(Boolean),
        }
      );

      setSuccess(`Definition cloned successfully: ${res.slug}`);
      setTimeout(() => {
        router.push(`/definitions/${res.id}`);
      }, 700);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to clone definition");
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <AppShell
      title="Clone Definition"
      subtitle="Create a new version-like copy from an existing workflow definition."
    >
      <div className="toolbar">
        <Link href={`/definitions/${id}`} className="button button-secondary">
          Back to Definition
        </Link>
      </div>

      {loading ? <div className="loading-text">Loading source definition...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}
      {success ? <div className="success-box">{success}</div> : null}

      {source ? (
        <div className="card section">
          <div className="form-grid">
            <div>
              <label className="field-label">Source Definition</label>
              <input className="input" value={`${source.name} (${source.slug})`} disabled />
            </div>

            <div>
              <label className="field-label">New Name</label>
              <input className="input" value={name} onChange={(e) => setName(e.target.value)} />
            </div>

            <div>
              <label className="field-label">New Slug</label>
              <input className="input" value={slug} onChange={(e) => setSlug(e.target.value)} />
            </div>

            <div>
              <label className="field-label">Description</label>
              <input className="input" value={description} onChange={(e) => setDescription(e.target.value)} />
            </div>

            <div>
              <label className="field-label">Tags</label>
              <input className="input" value={tags} onChange={(e) => setTags(e.target.value)} />
            </div>

            <div className="form-actions">
              <button
                className="button button-primary"
                disabled={submitting || !name || !slug}
                onClick={submitClone}
              >
                {submitting ? "Cloning..." : "Clone Definition"}
              </button>
            </div>
          </div>
        </div>
      ) : null}
    </AppShell>
  );
}
