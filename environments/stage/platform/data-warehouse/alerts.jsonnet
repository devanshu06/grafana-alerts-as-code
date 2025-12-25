local list = import "../../../../templates/alert-rule-template.jsonnet";
local env = "stage";

list(env, [
  {
    name: "sample-data-warehouse-alert",
    uid: "sample-data-warehouse-alert",
    title: "Sample Data-warehouse Alert",
    "for": "5m",
    labels: { severity: "warning", team: "platform" },
    annotations: {
      summary: "High usage in Data-warehouse",
      description: "Sample description for Data-warehouse alert in stage.",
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
