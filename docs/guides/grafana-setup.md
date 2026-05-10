---
id: grafana-setup
title: Grafana Setup
sidebar_label: Grafana Setup
---

# GRAFANA SETUP

`[INFO]` Zero-config integration — Grafana treats Sentinel like any Prometheus instance.

---

## Add Sentinel as a datasource

1. Open Grafana → **Connections** → **Data sources** → **Add new data source**
2. Select **Prometheus**
3. Set the URL to Sentinel's emitter port:

```
http://localhost:8080
```

4. Leave all other settings at defaults
5. Click **Save & test** — you should see `[OK] Data source is working`

---

## Query predictions

On any panel, add a second query using the Sentinel datasource.

Sentinel emits predictions with the original metric name suffixed with `_sentinel_predicted`:

```promql
# Original metric (from your Prometheus datasource)
http_request_duration_seconds{job="api"}

# Sentinel prediction (from the Sentinel datasource)
http_request_duration_seconds_sentinel_predicted{job="api", sentinel_horizon="5m"}
```

Both series appear on the same panel as overlapping lines.

---

## Prediction labels

Every Sentinel gauge carries these extra labels:

| Label | Example | Description |
|---|---|---|
| `sentinel_horizon` | `"5m"` | The prediction horizon configured in `WatchConfig` |
| `sentinel_version` | `"v3"` | Model version that produced the prediction |
| `sentinel_step` | `"1"`, `"2"` ... | Step index within the horizon, 1-indexed |

---

## Plotting individual horizon steps

If your horizon is `"5m"` with `granularity="1m"`, Sentinel emits 5 step gauges.
You can plot each step individually:

```promql
# Step 1 — prediction 1 minute ahead
http_request_duration_seconds_sentinel_predicted{sentinel_step="1"}

# Step 5 — prediction 5 minutes ahead
http_request_duration_seconds_sentinel_predicted{sentinel_step="5"}
```

Or plot all steps at once and let Grafana split them by label:

```promql
http_request_duration_seconds_sentinel_predicted{job="api"}
```

---

## Confidence bounds

If `emit_confidence_bounds=True` in your `SentinelConfig`, two additional series are available:

```promql
# Lower bound
http_request_duration_seconds_sentinel_predicted_lower{job="api", sentinel_horizon="5m"}

# Upper bound
http_request_duration_seconds_sentinel_predicted_upper{job="api", sentinel_horizon="5m"}
```

Use the **Fill below to** feature in Grafana Time Series panels to shade the confidence region.

---

## Alerting on predictions

You can alert on predicted values before a threshold is actually breached:

```promql
# Alert when predicted latency will exceed 500ms within the horizon
http_request_duration_seconds_sentinel_predicted{job="api", sentinel_step="5"} > 0.5
```

Set this as a Grafana alert rule with evaluation interval matching your `granularity`.

---

## Dashboard example

A recommended panel setup for a single watched metric:

| Panel | Query | Datasource |
|---|---|---|
| Actual vs Predicted | Both actual and `_sentinel_predicted` | Prometheus + Sentinel |
| Prediction confidence band | `_lower` and `_upper` with fill | Sentinel |
| Drift MAE | Custom stat panel from `sentinel.status()` | n/a |

:::info [INFO] Multiple datasources on one panel
Grafana supports mixing datasources per query on a single panel using **Mixed** as the
datasource. This lets you overlay the real metric (from Prometheus) and the prediction
(from Sentinel) without duplicating panels.
:::