local list = import "../../../../templates/alert-rule-template.jsonnet";
local env = "prod";

list(env, [
  {
    name: "sample-rds-alert",
    uid: "sample-rds-alert",
    title: "Sample Rds Alert",
    "for": "5m",
    labels: { severity: "warning", team: "platform" },
    annotations: {
      summary: "High usage in Rds",
      description: "Sample description for Rds alert in prod.",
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
