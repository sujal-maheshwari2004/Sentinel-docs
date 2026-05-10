---
id: emitted-metrics
title: Emitted Metrics
sidebar_label: Emitted Metrics
---

# EMITTED METRICS

`[INFO]` Full reference for all Prometheus gauges Sentinel emits on its `/metrics` endpoint.

---

## Gauge series

For each watched metric, Sentinel emits:

| Metric name | Condition | Description |
|---|---|---|
| `{metric}_sentinel_predicted` | Always | Predicted values, one gauge per horizon step |
| `{metric}_sentinel_predicted_lower` | `emit_confidence_bounds=True` | Lower confidence bound |
| `{metric}_sentinel_predicted_upper` | `emit_confidence_bounds=True` | Upper confidence bound |

Dots and hyphens in `{metric}` are replaced with underscores to satisfy Prometheus naming rules.

---

## Labels

Every emitted gauge carries the original metric's label set **plus** these Sentinel labels:

| Label | Example | Description |
|---|---|---|
| `sentinel_horizon` | `"5m"` | Prediction horizon from `WatchConfig.horizon` |
| `sentinel_version` | `"v3"` | Model version ID that produced the prediction |
| `sentinel_step` | `"1"` ... `"5"` | Step index within the horizon, 1-indexed |

---

## Example exposition output

For a metric `http_request_duration_seconds` with `horizon="5m"`, `granularity="1m"`,
and `labels={"job": "api"}`:

```
# HELP http_request_duration_seconds_sentinel_predicted Sentinel prediction for http_request_duration_seconds
# TYPE http_request_duration_seconds_sentinel_predicted gauge
http_request_duration_seconds_sentinel_predicted{job="api",sentinel_horizon="5m",sentinel_step="1",sentinel_version="v3"} 0.042
http_request_duration_seconds_sentinel_predicted{job="api",sentinel_horizon="5m",sentinel_step="2",sentinel_version="v3"} 0.044
http_request_duration_seconds_sentinel_predicted{job="api",sentinel_horizon="5m",sentinel_step="3",sentinel_version="v3"} 0.045
http_request_duration_seconds_sentinel_predicted{job="api",sentinel_horizon="5m",sentinel_step="4",sentinel_version="v3"} 0.047
http_request_duration_seconds_sentinel_predicted{job="api",sentinel_horizon="5m",sentinel_step="5",sentinel_version="v3"} 0.049
```

---

## Querying in PromQL

```promql
# All prediction steps for a metric
http_request_duration_seconds_sentinel_predicted{job="api"}

# Specific horizon step (prediction 3 minutes ahead)
http_request_duration_seconds_sentinel_predicted{job="api", sentinel_step="3"}

# Latest prediction from a specific model version
http_request_duration_seconds_sentinel_predicted{sentinel_version="v3"}

# Confidence band (requires emit_confidence_bounds=True)
http_request_duration_seconds_sentinel_predicted_lower{job="api", sentinel_horizon="5m"}
http_request_duration_seconds_sentinel_predicted_upper{job="api", sentinel_horizon="5m"}
```

---

## Update frequency

Gauges are updated every **10 seconds** by the emitter loop. The values reflect the
most recent inference run. Predictions are computed fresh on each tick from the latest
buffer state.

---

## Gauge lifecycle

Gauges are created **lazily** on the first prediction tick. Before a model is trained
(cold start), no gauges exist for that metric. After cold start, gauges persist for
the lifetime of the Sentinel process.

If a model is rolled back, the `sentinel_version` label on all affected gauges updates
on the next emitter tick to reflect the restored version.

---

## No-prediction ticks

If the model is not ready (cold start in progress) or the buffer has insufficient data,
the emitter skips that metric for the tick and logs:

```
[DEBUG] [http_request_duration_seconds] no prediction available this tick
```

Existing gauge values persist from the previous successful tick.