# Metrics Database Query Guide

This guide will help you identify the correct database and table for your metrics, and create effective queries for data visualization and alerting.

## Overview

Our metrics system uses ClickHouse as the backend database with Grafana as the visualization layer. This guide walks through the process of discovering metrics, understanding their structure, and creating queries.

## Getting Started

### Step 1: Access the Metrics Dashboard

Navigate to the [Metrics Collected v2 Dashboard](https://grafana.example.com/d/90cb11b7-5491-4cd1-bc25-5f3dd6226d9f/metrics-collected-v2?orgId=1&from=now-15m&to=now&timezone=browser&var-environment=prod&var-service=$__all&var-metricName=container_cpu_limit_raw&var-searchText=)

![Metrics Dashboard](assets/Dashboard.png)

### Step 2: Understand the Dashboard Selectors

The dashboard provides several filtering options at the top:

| Selector                | Description                                            | Example Values                                                        |
| ----------------------- | ------------------------------------------------------ | --------------------------------------------------------------------- |
| **Environment**   | Select the deployment environment                      | `prod`, `stage`                                                   |
| **Service**       | Filter by service name (source of metrics)             | `aws-cloudwatch-stream`, `kubelets-cadvisor-metrics`              |
| **Metric**        | Choose specific metrics (filtered by selected service) | `container_cpu_limit_raw`, `agent_network_requests_counter_total` |
| **Metric Search** | Search metrics by keyword                              | Enter keywords to find related metrics                                |

## Dashboard Panels Explained

### 1. Unique Metrics by Service

- **Purpose**: Shows metric distribution across services
- **Columns**:
  - `Service`: Service name
  - `TotalNumMetrics`: Number of metrics from that service
- **Use Case**: Identify which services are generating the most metrics

### 2. All Metrics by Type

- **Purpose**: Lists all available metrics with their storage details
- **Columns**:
  - `MetricName`: Name of the metric
  - `Tables`: ClickHouse table name (important for queries)
- **Use Case**: Find the exact table name for your target metric

### 3. Last 5 Values

- **Purpose**: Shows recent data samples for selected metrics
- **Key Columns**:
  - `ResourceAttributes`: Resource-level metadata
  - `Attributes`: Metric-specific attributes
  - `Values`: Actual metric values
  - `Sum`: Aggregated values (if applicable)
- **Use Case**: Understand data structure and validate data quality

### 4. Plot

- **Purpose**: Time series visualization of data ingestion
- **Use Case**: Check data consistency and identify gaps

## Creating Custom Queries

### Step 3: Access the Query Builder

1. Navigate to the [Explore page](https://grafana.example.com/explore?schemaVersion=1&panes=%7B%22lja%22:%7B%22datasource%22:%22ds-scout-altinity-ch%22,%22queries%22:%5B%7B%22refId%22:%22A%22,%22datasource%22:%7B%22type%22:%22vertamedia-clickhouse-datasource%22,%22uid%22:%22ds-scout-altinity-ch%22%7D%7D%5D,%22range%22:%7B%22from%22:%22now-5m%22,%22to%22:%22now%22%7D%7D%7D&orgId=1)
2. Configure the query settings:

![Query Settings](assets/ExploreQuerySetting.png)

### Step 4: Configure Database Connection

In the Query Settings panel:

| Setting                         | Value              | Description                                     |
| ------------------------------- | ------------------ | ----------------------------------------------- |
| **Database**              | `default`           | Main metrics database                           |
| **Table**                 | *From dashboard* | Use table name from "All Metrics by Type" panel |
| **Column timestamp type** | `DateTime64`     | ClickHouse timestamp format                     |
| **Timestamp Column**      | `TimeUnix`       | Column containing timestamp data                |

### Step 5: Write SQL Queries

Switch to the SQL Editor tab to create custom queries:

![SQL Editor](assets/ExploreSQLEditor.png)

## Query Examples

### Basic Metric Query

```sql
SELECT TimeUnix AS EntryTime, *
FROM $table 
WHERE 
  $timeFilter 
  AND ServiceName = 'kubelets-cadvisor-metrics'
  AND MetricName = 'container_cpu_request'
  AND ResourceAttributes['environment'] = 'prod'
LIMIT 10
```

### Resource-Specific Query

```sql
SELECT $timeSeries t,
  Attributes['PodName'] PodName,
  Attributes['container'] ContainerName,
  anyLast(Value) Value
FROM $table 
WHERE 
  $timeFilter 
  AND ServiceName = 'kubelets-cadvisor-metrics'
  AND MetricName = 'container_cpu_request'
  AND ResourceAttributes['environment'] = 'prod'
GROUP BY t, PodName, ContainerName
ORDER BY PodName, ContainerName
```

## Best Practices

### Query Optimization

- **Always use time filters**: Include `$timeFilter` to limit data scope
- **Filter early**: Add env, service and metric name filters in WHERE clause
- **Use appropriate aggregations**: GROUP BY time intervals for time series
- **Limit results**: Use LIMIT clause to prevent large result sets

### Common Patterns

- **Time series data**: Group by time intervals (minute, hour, day)
- **Resource filtering**: Use ResourceAttributes for environment, namespace, pod filtering
- **Metric-specific attributes**: Access custom attributes via Attributes column

### Data Types and Formats

- **Timestamps**: Always in `TimeUnix` column as `DateTime64`
- **Metric values**: Stored in `Value` column
- **Attributes/ResourceAttributes**: JSON-like access using bracket notation `['key']`
- **Resource metadata**: Available in `ResourceAttributes` column

## Troubleshooting

### Common Issues

1. **No data returned**: Check service name, metric name, and time range
2. **Table not found**: Verify table name from dashboard
3. **Attribute access errors**: Ensure correct syntax for nested attributes
4. **Performance issues**: Add appropriate filters and use LIMIT

### Debugging Tips

- Start with basic queries and add complexity gradually
- Use the "Last 5 Values" panel to understand data structure
- Verify metric availability in the selected time range
- Check attribute names and values in the raw data

## Additional Resources

- [ClickHouse SQL Reference](https://clickhouse.com/docs/en/sql-reference/)
