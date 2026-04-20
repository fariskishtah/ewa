"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";

export default function AppShell({
  title,
  subtitle,
  children,
}: {
  title: string;
  subtitle: string;
  children: React.ReactNode;
}) {
  const pathname = usePathname();

  function logout() {
    window.localStorage.removeItem("ewa_token");
    window.localStorage.removeItem("ewa_user");
    window.location.href = "/login";
  }

  return (
    <main className="app-layout">
      <aside className="sidebar">
        <div>
          <div className="sidebar-brand">
            <div className="sidebar-mark">E</div>
            <div>
              <div className="sidebar-title">EWA</div>
              <div className="sidebar-subtitle">Enterprise Workflow Agent</div>
            </div>
          </div>

          <nav className="sidebar-nav">
            <Link
              href="/dashboard"
              className={`sidebar-link ${pathname === "/dashboard" ? "active" : ""}`}
            >
              Summary
            </Link>

            <Link
              href="/definitions"
              className={`sidebar-link ${pathname === "/definitions" ? "active" : ""}`}
            >
              Definitions
            </Link>

            <Link
              href="/definitions/new"
              className={`sidebar-link ${pathname === "/definitions/new" ? "active" : ""}`}
            >
              New Definition
            </Link>

            <Link
              href="/trigger"
              className={`sidebar-link ${pathname === "/trigger" ? "active" : ""}`}
            >
              Trigger Workflow
            </Link>

            <Link
              href="/approvals"
              className={`sidebar-link ${pathname === "/approvals" ? "active" : ""}`}
            >
              Approvals
            </Link>

            <Link
              href="/runs"
              className={`sidebar-link ${pathname === "/runs" || pathname.startsWith("/runs/") ? "active" : ""}`}
            >
              Runs
            </Link>

            <Link
              href="/audit"
              className={`sidebar-link ${pathname === "/audit" ? "active" : ""}`}
            >
              Audit Logs
            </Link>
          </nav>
        </div>

        <div className="sidebar-footer">
          <button onClick={logout} className="button button-secondary sidebar-logout">
            Logout
          </button>
        </div>
      </aside>

      <section className="content-area">
        <div className="container">
          <section className="card hero-card">
            <div className="hero-row">
              <div>
                <h1 className="hero-title">{title}</h1>
                <p className="hero-subtitle">{subtitle}</p>
              </div>
            </div>
          </section>

          {children}
        </div>
      </section>
    </main>
  );
}
