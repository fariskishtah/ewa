export const API_URL =
  process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000";

export type LoginResponse = {
  access_token: string;
  token_type: string;
  expires_in: number;
  user: {
    id: string;
    email: string;
    full_name: string;
    role: string;
    is_active: boolean;
    is_verified: boolean;
    created_at: string;
    updated_at: string;
  };
};

export type WorkflowDefinition = {
  id: string;
  name: string;
  slug: string;
  description?: string | null;
  version: number;
  is_active: boolean;
  created_by: string | null;
  definition: Record<string, unknown>;
  tags?: string[] | null;
  created_at: string;
  updated_at: string;
};

export type WorkflowDefinitionCreatePayload = {
  name: string;
  slug: string;
  description?: string;
  tags?: string[];
  definition: Record<string, unknown>;
};

function handleUnauthorized() {
  if (typeof window !== "undefined") {
    window.localStorage.removeItem("ewa_token");
    window.localStorage.removeItem("ewa_user");

    if (window.location.pathname !== "/login") {
      window.location.href = "/login";
    }
  }
}

async function parseError(res: Response): Promise<never> {
  if (res.status === 401) {
    handleUnauthorized();
    throw new Error("Session expired. Please sign in again.");
  }

  const text = await res.text();
  throw new Error(text || `Request failed with status ${res.status}`);
}

export async function loginRequest(email: string, password: string): Promise<LoginResponse> {
  const res = await fetch(`${API_URL}/auth/login`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ email, password }),
  });

  if (!res.ok) {
    const text = await res.text();
    throw new Error(text || "Login failed");
  }

  return res.json();
}

export async function fetchWithAuth<T>(path: string, token: string): Promise<T> {
  const res = await fetch(`${API_URL}${path}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
    cache: "no-store",
  });

  if (!res.ok) {
    return parseError(res);
  }

  return res.json();
}

export async function postWithAuth<T>(
  path: string,
  token: string,
  body?: unknown
): Promise<T> {
  const res = await fetch(`${API_URL}${path}`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${token}`,
    },
    body: body ? JSON.stringify(body) : undefined,
  });

  if (!res.ok) {
    return parseError(res);
  }

  return res.json();
}
