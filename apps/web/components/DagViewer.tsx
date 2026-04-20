"use client";

type StepNode = {
  id?: string;
  name?: string;
  type?: string;
  on_success?: string | null;
  on_failure?: string | null;
  on_approve?: string | null;
  on_reject?: string | null;
};

type Props = {
  entryPoint?: string;
  steps: StepNode[];
};

type Edge = {
  from: string;
  to: string;
  label: string;
};

export default function DagViewer({ entryPoint, steps }: Props) {
  const safeSteps = steps.filter((s) => s.id);
  const edges: Edge[] = [];

  for (const step of safeSteps) {
    if (!step.id) continue;

    if (step.on_success) edges.push({ from: step.id, to: step.on_success, label: "success" });
    if (step.on_failure) edges.push({ from: step.id, to: step.on_failure, label: "failure" });
    if (step.on_approve) edges.push({ from: step.id, to: step.on_approve, label: "approve" });
    if (step.on_reject) edges.push({ from: step.id, to: step.on_reject, label: "reject" });
  }

  return (
    <div className="dag-wrap">
      <div className="dag-grid">
        {safeSteps.map((step) => (
          <div
            key={step.id}
            className={`dag-node ${entryPoint === step.id ? "dag-node-entry" : ""}`}
          >
            <div className="dag-node-top">
              <div className="dag-node-title">{step.name || step.id}</div>
              <div className="dag-node-type">{step.type || "STEP"}</div>
            </div>

            <div className="dag-node-id">{step.id}</div>

            {entryPoint === step.id ? (
              <div className="dag-node-entry-badge">ENTRY POINT</div>
            ) : null}
          </div>
        ))}
      </div>

      <div className="dag-edge-list">
        <div className="dag-edge-title">Transitions</div>

        {edges.length === 0 ? (
          <div className="small-muted">No transitions detected.</div>
        ) : (
          <div className="list-stack">
            {edges.map((edge, index) => (
              <div key={`${edge.from}-${edge.to}-${index}`} className="dag-edge-item">
                <span className="dag-edge-from">{edge.from}</span>
                <span className="dag-edge-arrow">→</span>
                <span className="dag-edge-to">{edge.to}</span>
                <span className="dag-edge-label">{edge.label}</span>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
