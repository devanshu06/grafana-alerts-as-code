# Centralized Grafana Alerting with Grizzly

## Quick Reference

| Resource | Description | Link |
|----------|-------------|------|
| **Deployment Guide** | Step-by-step instructions for using the Grizzly (`grr`) CLI | [deployment.md](./DEPLOYMENT.md) |
| **Query Builder Guide** | Complete guide for finding metrics and building ClickHouse queries | [querybuilder.md](./QueryBuilder.md) |
| **Metrics Dashboard** | Live dashboard for exploring available metrics | [Metrics Collected v2](https://grafana.example.com/d/90cb11b7-5491-4cd1-bc25-5f3dd6226d9f/metrics-collected-v2) |
| **Query Explorer** | Interactive query builder interface | [Grafana Explore](https://grafana.example.com/explore) |

> **Note:** For public availability, all original internal URLs, database names, and project-specific identifiers have been replaced with generic placeholders. This project currently only supports **ClickHouse** as the source database for alert metrics.

## Overview

This repository provides a centralized way to manage Grafana alerting rules using** **[Jsonnet](https://jsonnet.org/) and Grafana Grizzly. All alert rules are defined as code. Alerts in** ****Stage** and** **Prod** environments are maintained consistently with the codebase. The objective is to allow users to review, modify, or create alerts directly via code.

**How it works:** Alert rules are organized by environment and functional area. Alerts are defined in separate Jsonnet files using a common template and are imported into an environment-specific Jsonnet file.

## Repository Structure

```bash
.
├── environments/
│   ├── stage/
│   │   ├── platform/
│   │   │   ├── api-gw/alerts.jsonnet
│   │   │   └── ...
│   │   └── stage-alerts.jsonnet
│   └── prod/
│       ├── platform/
│       │   ├── api-gw/alerts.jsonnet
│       │   └── ...
│       └── prod-alerts.jsonnet
├── lib/
│   ├── alert-utils.libsonnet
│   ├── folder-utils.libsonnet
│   ├── notification-channel-utils.libsonnet
│   └── notification-policy-utils.libsonnet
├── templates/
│   ├── alert-rule-template.jsonnet
│   ├── folder-template.jsonnet
│   ├── notification-channel-template.jsonnet
│   └── notification-policy-template.jsonnet
├── main.jsonnet
└── README.md
```

## Alert Rule Definition

### Template Fields

| Field                         | Description                                              | Example                                                  | Required |
| ----------------------------- | -------------------------------------------------------- | -------------------------------------------------------- | -------- |
| **name**                | Unique identifier for the alert rule                     | `"high-cpu-usage"`                                     | ✅       |
| **uid**                 | Unique identifier for dashboard integration              | `"high-cpu-usage"`                                     | ✅       |
| **title**               | Clear name describing the alert condition                | `"High CPU Usage > 80%"`                               | ✅       |
| **query**               | Metric query to evaluate                                 | `<Your ClickHouse Query>`                              | ✅       |
| **reducer**             | Aggregation method (`last`, `avg`, `min`, `max`) | `"last"`                                               | ✅       |
| **reduceSettings**      | Configuration for reducer behavior                       | `{ mode: "strict" }`                                   | ❌       |
| **evaluator**           | Comparison type and threshold parameters                 | `{ type: "gt", params: [80] }`                         | ✅       |
| **for**                 | Duration the condition must hold true                    | `"5m0s"`                                               | ✅       |
| **labels**              | Categorization for routing (severity, team)              | `{ severity: "critical", team: "platform" }`           | ✅       |
| **annotations**         | Contextual information and links                         | `{ summary: "High CPU detected", description: "..." }` | ✅       |
| **interval**            | Evaluation frequency in seconds                          | `60`                                                   | ✅       |
| **database**            | Source database name                                     | `"default"`                                               | ✅       |
| **table**               | Source table name                                        | `"otel_metrics_gauge"`                                 | ✅       |
| **dateTimeColDataType** | DateTime column data type                                | `"TimeUnix"`                                           | ✅       |
| **dateTimeType**        | DateTime format type                                     | `"DATETIME64"`                                         | ✅       |
| **noDataState**         | Behavior when no data                                    | `"NoData"` or `"Alerting"`                           | ❌       |
| **execErrState**        | Behavior on execution error                              | `"Alerting"` or `"OK"`                               | ❌       |

### Reducer Options

| Reducer         | Description                          | Use Case             |
| --------------- | ------------------------------------ | -------------------- |
| **last**  | Evaluates the most recent data point | Real-time metrics    |
| **avg**   | Average value over evaluation window | Smoothing noisy data |
| **min**   | Minimum value over evaluation window | Detecting drops      |
| **max**   | Maximum value over evaluation window | Detecting spikes     |
| **sum**   | Sum of all values                    | Total counts/volumes |
| **count** | Count of data points                 | Data availability    |

### Handling Non-numeric Values in Reducer Setting Mode

| Mode                | Description                                      |
| ------------------- | ------------------------------------------------ |
| **Strict**    | Fails if non-numeric values present              |
| **dropNN**    | Ignores non-numeric values during reduction      |
| **replaceNN** | Replaces non-numeric values with specified value |

[More about Reducers](https://grafana.com/docs/grafana/latest/panels-visualizations/query-transform-data/expression-queries/#reduce)

### Evaluator Options

| Evaluator               | Symbol      | Description              | Example                                         | Use Case             |
| ----------------------- | ----------- | ------------------------ | ----------------------------------------------- | -------------------- |
| **gt**            | `>`       | Greater than threshold   | `{ type: "gt", params: [80] }`                | High resource usage  |
| **lt**            | `<`       | Less than threshold      | `{ type: "lt", params: [20] }`                | Low availability     |
| **eq**            | `=`       | Equal to threshold       | `{ type: "eq", params: [0] }`                 | Exact matches        |
| **ne**            | `≠`      | Not equal to threshold   | `{ type: "ne", params: [0] }`                 | Non-zero conditions  |
| **gte**           | `≥`      | Greater than or equal    | `{ type: "gte", params: [75] }`               | Threshold boundaries |
| **lte**           | `≤`      | Less than or equal       | `{ type: "lte", params: [25] }`               | Upper limits         |
| **within_range**  | `≤ x ≤` | Value between thresholds | `{ type: "within_range", params: [20, 80] }`  | Normal ranges        |
| **outside_range** | `< x >`   | Value outside thresholds | `{ type: "outside_range", params: [20, 80] }` | Abnormal ranges      |

[More about Evaluators](https://grafana.com/docs/grafana/latest/alerting/fundamentals/alert-rules/queries-conditions/#threshold)

### Example Alert Rule

```jsonnet
local list = import "../../../../../templates/alert-rule-template.jsonnet";
local env = "prod"; 		// change the name based on env

list(env, [
  {
    name: "alert-name",
    uid: "alert-name",
    title: "Alert Title > 80 %",
    "for": "5m0s",
    labels: { severity: "critical", team: "platform" },
    reducer: "last",
    reduceSettings: { mode: "" },
    evaluator: { type: "gt", params: [80] },
    annotations: {
      summary: "",
      description: "",
      runbook_url: "https://example.com",
      dashboard_url: "https://example.com",
      valueString: "{{ $value }}",
    },
    interval: 60,
    database: "default",
    table: "otel_metrics_gauge",
    dateTimeColDataType: "TimeUnix",
    dateTimeType: "DATETIME64",
    query: |||
        <Your Clickhouse Query>
    |||,
  },
```

## Additional Templates

* **Folder Template:** Manages Grafana alert folders.
* **Notification Channel Template:** Defines alert contact points (Slack, email).
* **Notification Policy Template:** Defines routing based on labels (severity, owner).

## Adding or Modifying Alerts

1. Navigate to the correct **`alerts.jsonnet`** under the desired environment and category.
2. Use the provided alert template.
3. Define clear labels and annotations.
4. Verify alert rule logic and fields.
