local list = import "../../../../templates/alert-rule-template.jsonnet";
local env = "stage";

list(env, [
  {
    name: "sample-eks-alert",
    uid: "sample-eks-alert",
    title: "Sample Eks Alert",
    "for": "5m",
    labels: { severity: "warning", team: "platform" },
    annotations: {
      summary: "High usage in Eks",
      description: "Sample description for Eks alert in stage.",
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
