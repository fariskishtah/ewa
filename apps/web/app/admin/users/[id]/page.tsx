"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { useParams, useRouter } from "next/navigation";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import RequireRole from "@/components/RequireRole";
import { useToast } from "@/components/ToastProvider";
import { fetchWithAuth } from "@/lib/api";

const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000";

type UserItem = {
  id: string;
  email: string;
  full_name: string;
  role: string;
  is_active: boolean;
  is_verified: boolean;
  created_at: string;
  updated_at: string;
};

export default function AdminUserDetailPage() {
  return (
    <AuthGuard>
      <RequireRole role="ADMIN">
        <AdminUserDetailContent />
      </RequireRole>
    </AuthGuard>
  );
}

function AdminUserDetailContent() {
  const params = useParams();
  const router = useRouter();
  const { pushToast } = useToast();
  const userId = params.id as string;

  const [user, setUser] = useState<UserItem | null>(null);
  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [loading, setLoading] = useState(true);
  const [savingProfile, setSavingProfile] = useState(false);
  const [savingPassword, setSavingPassword] = useState(false);
  const [error, setError] = useState("");

  async function loadUser() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      const res = await fetchWithAuth<UserItem>(`/users/${userId}`, token);
      setUser(res);
      setFullName(res.full_name);
      setEmail(res.email);
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to load user";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    if (userId) loadUser();
  }, [userId]);

  async function saveProfile() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setSavingProfile(true);
    setError("");

    try {
      const res = await fetch(`${API_URL}/users/${userId}/profile`, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          full_name: fullName,
          email,
        }),
      });

      if (!res.ok) throw new Error(await res.text());

      pushToast("success", "User profile updated successfully.");
      await loadUser();
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to update profile";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setSavingProfile(false);
    }
  }

  async function resetPassword() {
    const token = window.localStorage.getItem("ewa_token");
    if (!token || !newPassword) return;

    setSavingPassword(true);
    setError("");

    try {
      const res = await fetch(`${API_URL}/users/${userId}/reset-password`, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          new_password: newPassword,
        }),
      });

      if (!res.ok) throw new Error(await res.text());

      setNewPassword("");
      pushToast("success", "Password reset successfully.");
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to reset password";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setSavingPassword(false);
    }
  }

  return (
    <AppShell
      title="User Details"
      subtitle="Edit a user profile and perform admin password reset actions."
    >
      <div className="toolbar">
        <Link href="/admin/users" className="button button-secondary">
          Back to Users
        </Link>
      </div>

      {loading ? <div className="loading-text">Loading user...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {user ? (
        <>
          <section className="card section">
            <h2 className="section-title">Profile</h2>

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
                <label className="field-label">Role</label>
                <input className="input" value={user.role} disabled />
              </div>

              <div>
                <label className="field-label">Active</label>
                <input className="input" value={String(user.is_active)} disabled />
              </div>

              <div className="form-actions">
                <button
                  className="button button-primary"
                  disabled={savingProfile || !fullName || !email}
                  onClick={saveProfile}
                >
                  {savingProfile ? "Saving..." : "Save Profile"}
                </button>
              </div>
            </div>
          </section>

          <section className="card section">
            <h2 className="section-title">Reset Password</h2>

            <div className="form-grid">
              <div>
                <label className="field-label">New Password</label>
                <input
                  className="input"
                  type="password"
                  value={newPassword}
                  onChange={(e) => setNewPassword(e.target.value)}
                />
              </div>

              <div className="form-actions">
                <button
                  className="button button-primary"
                  disabled={savingPassword || !newPassword}
                  onClick={resetPassword}
                >
                  {savingPassword ? "Resetting..." : "Reset Password"}
                </button>
              </div>
            </div>
          </section>
        </>
      ) : null}
    </AppShell>
  );
}
