local list = import "../../../../templates/alert-rule-template.jsonnet";
local env = "stage";

list(env, [
  {
    name: "sample-elasticache-alert",
    uid: "sample-elasticache-alert",
    title: "Sample Elasticache Alert",
    "for": "5m",
    labels: { severity: "warning", team: "platform" },
    annotations: {
      summary: "High usage in Elasticache",
      description: "Sample description for Elasticache alert in stage.",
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
