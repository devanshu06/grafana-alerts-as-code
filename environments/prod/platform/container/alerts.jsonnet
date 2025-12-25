local list = import "../../../../templates/alert-rule-template.jsonnet";
local env = "prod";

list(env, [
  {
    name: "sample-container-alert",
    uid: "sample-container-alert",
    title: "Sample Container Alert",
    "for": "5m",
    labels: { severity: "warning", team: "platform" },
    annotations: {
      summary: "High usage in Container",
      description: "Sample description for Container alert in prod.",
    },
    evaluator: { type: "gt", params: [80] },
    interval: 60,
    database: "default",
    table: "otel_metrics_gauge",
    query: |||
      SELECT 1
    |||
  }
])
