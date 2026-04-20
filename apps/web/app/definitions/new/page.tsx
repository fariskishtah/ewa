"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useMemo, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import { postWithAuth } from "@/lib/api";

const defaultSteps = [
  {
    id: "approve_step",
    type: "APPROVAL",
    name: "Manager approval",
    config: { message: "Approve this request" },
    on_approve: "notify_step",
    on_reject: "end_step",
    retry: { max_attempts: 1, backoff_seconds: 0 }
  },
  {
    id: "notify_step",
    type: "SLACK_MESSAGE",
    name: "Notify channel",
    config: {
      channel: "ops-alerts",
      message: "Approved and proceeding"
    },
    on_success: "end_step",
    retry: { max_attempts: 1, backoff_seconds: 0 }
  },
  {
    id: "end_step",
    type: "TRANSFORM",
    name: "Finish workflow",
    config: { result: "done" },
    retry: { max_attempts: 1, backoff_seconds: 0 }
  }
];

export default function NewDefinitionPage() {
  return (
    <AuthGuard>
      <NewDefinitionContent />
    </AuthGuard>
  );
}

function NewDefinitionContent() {
  const router = useRouter();

  const [name, setName] = useState("");
  const [slug, setSlug] = useState("");
  const [description, setDescription] = useState("");
  const [tags, setTags] = useState("demo,workflow");
  const [entryPoint, setEntryPoint] = useState("approve_step");
  const [stepsJson, setStepsJson] = useState(JSON.stringify(defaultSteps, null, 2));
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  const previewDefinition = useMemo(() => {
    try {
      const parsedSteps = JSON.parse(stepsJson);
      return {
        entry_point: entryPoint,
        steps: parsedSteps,
      };
    } catch {
      return null;
    }
  }, [entryPoint, stepsJson]);

  async function submit() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setSubmitting(true);
    setError("");
    setSuccess("");

    try {
      const parsedSteps = JSON.parse(stepsJson);

      const payload = {
        name,
        slug,
        description,
        tags: tags
          .split(",")
          .map((x) => x.trim())
          .filter(Boolean),
        definition: {
          entry_point: entryPoint,
          steps: parsedSteps,
        },
      };

      const res = await postWithAuth<{ id: string; slug: string }>(
        "/workflows/definitions",
        token,
        payload
      );

      setSuccess(`Workflow definition created successfully: ${res.slug}`);
      setTimeout(() => {
        router.push(`/definitions/${res.id}`);
      }, 700);
    } catch (err) {
      if (err instanceof SyntaxError) {
        setError("Steps JSON is invalid.");
      } else {
        setError(err instanceof Error ? err.message : "Failed to create definition");
      }
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <AppShell
      title="Create Workflow Definition"
      subtitle="Build a reusable workflow template with structured metadata and a lighter JSON builder flow."
    >
      <div className="card section">
        <div className="form-grid">
          <div>
            <label className="field-label">Name</label>
            <input
              className="input"
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="Approval Flow for Ops"
            />
          </div>

          <div>
            <label className="field-label">Slug</label>
            <input
              className="input"
              value={slug}
              onChange={(e) => setSlug(e.target.value)}
              placeholder="approval-flow-for-ops"
            />
          </div>

          <div>
            <label className="field-label">Description</label>
            <input
              className="input"
              value={description}
              onChange={(e) => setDescription(e.target.value)}
              placeholder="Short workflow description"
            />
          </div>

          <div>
            <label className="field-label">Tags (comma separated)</label>
            <input
              className="input"
              value={tags}
              onChange={(e) => setTags(e.target.value)}
              placeholder="demo,approval,ops"
            />
          </div>

          <div>
            <label className="field-label">Entry Point</label>
            <input
              className="input"
              value={entryPoint}
              onChange={(e) => setEntryPoint(e.target.value)}
              placeholder="approve_step"
            />
          </div>

          <div>
            <label className="field-label">Steps JSON</label>
            <textarea
              className="textarea"
              style={{ minHeight: 380 }}
              value={stepsJson}
              onChange={(e) => setStepsJson(e.target.value)}
            />
          </div>

          {error ? <div className="alert-error">{error}</div> : null}
          {success ? <div className="success-box">{success}</div> : null}

          <div className="form-actions">
            <button
              className="button button-primary"
              disabled={submitting || !name || !slug || !previewDefinition}
              onClick={submit}
            >
              {submitting ? "Creating..." : "Create Definition"}
            </button>

            <Link href="/definitions" className="button button-secondary">
              Back to Definitions
            </Link>
          </div>
        </div>
      </div>

      <section className="card section">
        <h2 className="section-title">Definition Preview</h2>
        <div className="json-box">
          {previewDefinition ? JSON.stringify(previewDefinition, null, 2) : "Invalid steps JSON"}
        </div>
      </section>
    </AppShell>
  );
}
