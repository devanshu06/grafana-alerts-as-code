local list = import "../../../../templates/alert-rule-template.jsonnet";
local env = "stage";

list(env, [
  {
    name: "sample-otps-alert",
    uid: "sample-otps-alert",
    title: "Sample Otps Alert",
    "for": "5m",
    labels: { severity: "warning", team: "platform" },
    annotations: {
      summary: "High usage in Otps",
      description: "Sample description for Otps alert in stage.",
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
