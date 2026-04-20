"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import RequireRole from "@/components/RequireRole";
import { useToast } from "@/components/ToastProvider";
import { postWithAuth } from "@/lib/api";

export default function NewAdminUserPage() {
  return (
    <AuthGuard>
      <RequireRole role="ADMIN">
        <NewAdminUserContent />
      </RequireRole>
    </AuthGuard>
  );
}

function NewAdminUserContent() {
  const router = useRouter();
  const { pushToast } = useToast();

  const [email, setEmail] = useState("");
  const [fullName, setFullName] = useState("");
  const [password, setPassword] = useState("");
  const [role, setRole] = useState("VIEWER");
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");

  async function createUser() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setSubmitting(true);
    setError("");

    try {
      await postWithAuth("/users", token, {
        email,
        full_name: fullName,
        password,
        role,
      });

      pushToast("success", "User created successfully.");
      router.push("/admin/users");
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to create user";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <AppShell
      title="Create User"
      subtitle="Create a new platform user and assign an initial role."
    >
      <div className="card section">
        <div className="form-grid">
          <div>
            <label className="field-label">Full Name</label>
            <input className="input" value={fullName} onChange={(e) => setFullName(e.target.value)} />
          </div>

          <div>
            <label className="field-label">Email</label>
            <input className="input" value={email} onChange={(e) => setEmail(e.target.value)} />
          </div>

          <div>
            <label className="field-label">Password</label>
            <input className="input" type="password" value={password} onChange={(e) => setPassword(e.target.value)} />
          </div>

          <div>
            <label className="field-label">Role</label>
            <select className="select" value={role} onChange={(e) => setRole(e.target.value)}>
              <option value="ADMIN">ADMIN</option>
              <option value="OPERATOR">OPERATOR</option>
              <option value="APPROVER">APPROVER</option>
              <option value="VIEWER">VIEWER</option>
            </select>
          </div>

          {error ? <div className="alert-error">{error}</div> : null}

          <div className="form-actions">
            <button
              className="button button-primary"
              disabled={submitting || !email || !fullName || !password}
              onClick={createUser}
            >
              {submitting ? "Creating..." : "Create User"}
            </button>

            <Link href="/admin/users" className="button button-secondary">
              Back to Users
            </Link>
          </div>
        </div>
      </div>
    </AppShell>
  );
}
