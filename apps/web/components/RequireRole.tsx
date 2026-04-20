"use client";

import { useEffect, useState } from "react";

export default function RequireRole({
  role,
  children,
}: {
  role: string;
  children: React.ReactNode;
}) {
  const [allowed, setAllowed] = useState<boolean | null>(null);

  useEffect(() => {
    const raw = window.localStorage.getItem("ewa_user");
    if (!raw) {
      window.location.href = "/login";
      return;
    }

    try {
      const user = JSON.parse(raw);
      if (user?.role === role) {
        setAllowed(true);
      } else {
        window.location.href = "/dashboard";
      }
    } catch {
      window.location.href = "/login";
    }
  }, [role]);

  if (allowed === null) {
    return <div className="loading-text">Checking access...</div>;
  }

  return <>{children}</>;
}
