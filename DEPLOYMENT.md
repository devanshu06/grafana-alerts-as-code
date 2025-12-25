# Deployment Guide with Grafana Grizzly

This project uses **[Grafana Grizzly](https://github.com/grafana/grizzly)** to manage Grafana resources (Alerts, Folders, Notification Policies) as code. Grizzly allows you to preview changes, diff them against a live Grafana instance, and apply them.

## Prerequisites

1. **Install Grizzly:**
   Follow the instructions on the [Grizzly GitHub repository](https://github.com/grafana/grizzly#installation).
   ```bash
   # Example using go
   go install github.com/grafana/grizzly/cmd/grr@latest
   ```

2. **Configure Authentication:**
   Grizzly requires a Grafana URL and an API Token (or Service Account Token) with admin permissions.
   ```bash
   export GRAFANA_URL=https://your-grafana-instance.com
   export GRAFANA_TOKEN=glsa_your_service_account_token
   ```

## Essential Commands

### 1. Export (Render Local State)
Generates the JSON output from your Jsonnet code without sending it to Grafana. This is the equivalent of a "preview" or "dry-run" to see the rendered resources.
```bash
grr export main.jsonnet
```

### 2. Diff
Compares your local code against the resources currently live in Grafana. It shows you exactly what will be created, updated, or deleted.
```bash
grr diff main.jsonnet
```

### 3. Apply
Deploys the changes to your Grafana instance.
```bash
grr apply main.jsonnet
```

### 4. Watch (Development Mode)
Automatically applies changes to Grafana whenever you save a file. Use this with caution in production!
```bash
grr watch . main.jsonnet
```

---

## Environment Workflow

The project is structured to support multiple environments (`stage`, `prod`). 

### Running for a specific environment
While `main.jsonnet` includes all environments, you can also run grizzly against individual environment files if they are configured as valid grizzly targets:

```bash
# To apply only production alerts
grr apply environments/prod/prod-alerts.jsonnet
```

### Handling Secrets
In this repository, secrets are currently using placeholders `${VARIABLE_NAME}`. In a production CI/CD pipeline, you should replace these placeholders or use Jsonnet Top Level Arguments (TLAs) / External Variables (`extVar`).

**Example using `extVar` in Grizzly:**
If you revert the code to use `std.extVar`, you can pass them via the command line:
```bash
grr apply main.jsonnet \
  --var STAGE_PAGERDUTY_KEY=$STAGE_PD_KEY \
  --var PROD_PAGERDUTY_KEY=$PROD_PD_KEY
```

## Best Practices

1. **Always Diff Before Apply:** Never run `grr apply` without reviewing `grr diff` first to avoid accidental deletions or updates.
2. **Use Folders:** Alerts are organized into folders (e.g., `Alerts-prod`). Grizzly manages these folders based on the `folder-template.jsonnet`.
3. **CI/CD Integration:** Integrate `grr diff` into your Pull Request workflow and `grr apply` into your main branch deployment pipeline.

```