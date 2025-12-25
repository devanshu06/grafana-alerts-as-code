local list = import "../../../../templates/alert-rule-template.jsonnet";
local env = "prod";

list(env, [
  {
    name: "sample-sqs-alert",
    uid: "sample-sqs-alert",
    title: "Sample Sqs Alert",
    "for": "5m",
    labels: { severity: "warning", team: "platform" },
    annotations: {
      summary: "High usage in Sqs",
      description: "Sample description for Sqs alert in prod.",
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
