import {
  demoApprovalsPage,
  demoAuditPage,
  demoDashboard,
  demoDefinitions,
  demoRunsPage,
  demoUser,
  demoUsersPage,
} from "./demo-data";

const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000";
const DEMO_MODE = process.env.NEXT_PUBLIC_DEMO_MODE === "true";

function demoResponse(path: string) {
  if (path === "/dashboard/summary") return demoDashboard;
  if (path === "/workflows/definitions") return demoDefinitions;
  if (path.startsWith("/workflows/runs")) return demoRunsPage;
  if (path.startsWith("/approvals")) return demoApprovalsPage;
  if (path.startsWith("/audit/logs")) return demoAuditPage;
  if (path.startsWith("/users")) return demoUsersPage;
  if (path === "/auth/me") return demoUser;
  return null;
}

export async function fetchWithAuth<T>(path: string, token?: string): Promise<T> {
  if (DEMO_MODE) {
    const data = demoResponse(path);
    if (data !== null) return data as T;
  }

  const res = await fetch(`${API_URL}${path}`, {
    headers: {
      "Content-Type": "application/json",
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    cache: "no-store",
  });

  if (res.status === 401 && typeof window !== "undefined") {
    window.localStorage.removeItem("ewa_token");
    window.localStorage.removeItem("ewa_user");
    window.location.href = "/login";
    throw new Error("Unauthorized");
  }

  if (!res.ok) {
    let text = "Request failed";
    try {
      text = await res.text();
    } catch {}
    throw new Error(text);
  }

  return res.json();
}

export async function postJson<T>(path: string, body: unknown, token?: string): Promise<T> {
  if (DEMO_MODE && path === "/auth/login") {
    const asAny = body as { email?: string; password?: string };
    if (asAny?.email === "admin@example.com" && asAny?.password === "Admin1234!") {
      return {
        access_token: "demo-token",
        token_type: "bearer",
        expires_in: 3600,
        user: demoUser,
      } as T;
    }
    throw new Error('{"detail":"Invalid email or password"}');
  }

  const res = await fetch(`${API_URL}${path}`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: JSON.stringify(body),
  });

  if (!res.ok) {
    let text = "Request failed";
    try {
      text = await res.text();
    } catch {}
    throw new Error(text);
  }

  return res.json();
}
