"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import AuthGuard from "@/components/AuthGuard";
import AppShell from "@/components/AppShell";
import Pagination from "@/components/Pagination";
import RequireRole from "@/components/RequireRole";
import { useToast } from "@/components/ToastProvider";
import { downloadCsv, downloadJson } from "@/lib/download";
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

type UsersResponse = {
  items: UserItem[];
  total: number;
  page: number;
  page_size: number;
  pages: number;
};

export default function AdminUsersPage() {
  return (
    <AuthGuard>
      <RequireRole role="ADMIN">
        <AdminUsersContent />
      </RequireRole>
    </AuthGuard>
  );
}

function AdminUsersContent() {
  const { pushToast } = useToast();
  const [data, setData] = useState<UsersResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [busyId, setBusyId] = useState("");
  const [error, setError] = useState("");
  const [query, setQuery] = useState("");
  const [page, setPage] = useState(1);

  async function loadUsers(targetPage = page, nextQuery = query) {
    const token = window.localStorage.getItem("ewa_token");
    if (!token) return;

    setLoading(true);
    setError("");

    try {
      const params = new URLSearchParams();
      params.set("page", String(targetPage));
      params.set("page_size", "10");
      if (nextQuery.trim()) params.set("q", nextQuery.trim());

      const res = await fetchWithAuth<UsersResponse>(`/users?${params.toString()}`, token);
      setData(res);
      setPage(targetPage);
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to load users";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    loadUsers(1, "");
  }, []);

  async function toggleUser(user: UserItem) {
    const token = window.localStorage.getItem("ewa_token");
    const rawUser = window.localStorage.getItem("ewa_user");
    if (!token) return;

    try {
      if (rawUser) {
        const currentUser = JSON.parse(rawUser);
        if (currentUser?.id === user.id && user.is_active) {
          pushToast("error", "You cannot deactivate your own account.");
          return;
        }
      }
    } catch {}

    setBusyId(user.id);
    setError("");

    try {
      const res = await fetch(`${API_URL}/users/${user.id}/status`, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({ is_active: !user.is_active }),
      });

      if (!res.ok) throw new Error(await res.text());

      pushToast("success", `User ${user.is_active ? "deactivated" : "activated"} successfully.`);
      await loadUsers(page, query);
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to update user";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setBusyId("");
    }
  }

  async function updateRole(user: UserItem, role: string) {
    const token = window.localStorage.getItem("ewa_token");
    const rawUser = window.localStorage.getItem("ewa_user");
    if (!token) return;

    try {
      if (rawUser) {
        const currentUser = JSON.parse(rawUser);
        if (currentUser?.id === user.id && role !== "ADMIN") {
          pushToast("error", "You cannot downgrade your own admin role.");
          return;
        }
      }
    } catch {}

    setBusyId(user.id);
    setError("");

    try {
      const res = await fetch(`${API_URL}/users/${user.id}/role`, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({ role }),
      });

      if (!res.ok) throw new Error(await res.text());

      pushToast("success", "User role updated successfully.");
      await loadUsers(page, query);
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to update role";
      setError(msg);
      pushToast("error", msg);
    } finally {
      setBusyId("");
    }
  }

  function exportJson() {
    downloadJson("admin-users.json", data?.items || []);
    pushToast("success", "Users exported as JSON.");
  }

  function exportCsv() {
    const rows = (data?.items || []).map((user) => ({
      id: user.id,
      email: user.email,
      full_name: user.full_name,
      role: user.role,
      is_active: user.is_active,
      is_verified: user.is_verified,
      created_at: user.created_at,
      updated_at: user.updated_at,
    }));
    downloadCsv("admin-users.csv", rows);
    pushToast("success", "Users exported as CSV.");
  }

  return (
    <AppShell
      title="Admin Users"
      subtitle="Manage platform users, roles, and active account states."
    >
      <div className="toolbar">
        <div className="filters-row">
          <input
            className="input"
            placeholder="Search by email or full name"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
          />
        </div>

        <div className="action-row">
          <span className="small-muted">Users: {data?.total || 0}</span>
          <button onClick={() => loadUsers(1, query)} className="button button-secondary">
            Search
          </button>
          <button onClick={() => { setQuery(""); loadUsers(1, ""); }} className="button button-secondary">
            Reset
          </button>
          <button onClick={exportJson} className="button button-secondary">
            Export JSON
          </button>
          <button onClick={exportCsv} className="button button-secondary">
            Export CSV
          </button>
          <Link href="/admin/users/new" className="button button-primary">
            New User
          </Link>
        </div>
      </div>

      {loading ? <div className="loading-text">Loading users...</div> : null}
      {error ? <div className="alert-error">{error}</div> : null}

      {!loading && data && data.items.length === 0 ? (
        <div className="empty-state">No users found.</div>
      ) : null}

      <div className="list-stack">
        {data?.items.map((user) => (
          <div key={user.id} className="card section">
            <div className="list-row">
              <div>
                <div className="list-title">{user.full_name}</div>
                <div className="small-muted">{user.email}</div>
              </div>
              <span className={`badge-pill ${user.is_active ? "badge-approved" : "badge-rejected"}`}>
                {user.is_active ? "ACTIVE" : "INACTIVE"}
              </span>
            </div>

            <div className="small-muted">Verified: {String(user.is_verified)}</div>
            <div className="small-muted">Created: {user.created_at}</div>

            <div className="form-grid" style={{ marginTop: 14 }}>
              <div>
                <label className="field-label">Role</label>
                <select
                  className="select"
                  value={user.role}
                  disabled={busyId === user.id}
                  onChange={(e) => updateRole(user, e.target.value)}
                >
                  <option value="ADMIN">ADMIN</option>
                  <option value="OPERATOR">OPERATOR</option>
                  <option value="APPROVER">APPROVER</option>
                  <option value="VIEWER">VIEWER</option>
                </select>
              </div>
            </div>

            <div className="action-row">
              <Link href={`/admin/users/${user.id}`} className="button button-primary">
                Details
              </Link>
              <button
                className="button button-secondary"
                disabled={busyId === user.id}
                onClick={() => toggleUser(user)}
              >
                {busyId === user.id ? "Updating..." : user.is_active ? "Deactivate" : "Activate"}
              </button>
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
          onPrev={() => loadUsers(page - 1, query)}
          onNext={() => loadUsers(page + 1, query)}
        />
      ) : null}
    </AppShell>
  );
}
