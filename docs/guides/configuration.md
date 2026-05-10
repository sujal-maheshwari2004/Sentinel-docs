---
id: configuration
title: Configuration
sidebar_label: Configuration
---

# CONFIGURATION

`[INFO]` Full reference for `SentinelConfig` and `WatchConfig`.

---

## SentinelConfig

Top-level configuration object passed to `Sentinel(config)`.

```python
from sentinel import SentinelConfig

config = SentinelConfig(
    prometheus_url="http://localhost:9090",
    emitter_port=8080,
    artifact_store="./sentinel_artifacts",
    max_versions_per_metric=5,
    scrape_timeout=10,
    emit_confidence_bounds=False,
    watches=[...],
)
```

| Field | Type | Default | Description |
|---|---|---|---|
| `prometheus_url` | `str` | `"http://localhost:9090"` | URL of your Prometheus instance |
| `emitter_port` | `int` | `8080` | Port Sentinel serves `/metrics` on |
| `artifact_store` | `str` | `"./sentinel_artifacts"` | Directory for persisted model artifacts |
| `max_versions_per_metric` | `int` | `5` | How many model versions to retain per metric |
| `scrape_timeout` | `int` | `10` | HTTP timeout in seconds for Prometheus requests |
| `emit_confidence_bounds` | `bool` | `False` | Whether to emit `_lower` and `_upper` bound gauges |
| `watches` | `list[WatchConfig]` | `[]` | List of metrics to watch |

---

## WatchConfig

One `WatchConfig` per metric you want Sentinel to track and predict.

```python
from sentinel import WatchConfig
from sentinel.pipeline.models import ARIMAModel

watch = WatchConfig(
    metric="http_request_duration_seconds",
    labels={"job": "api", "status": "200"},
    model_class=ARIMAModel,
    granularity="1m",
    horizon="5m",
    lookback="30m",
    cron="0 */6 * * *",
    drift_finetune_threshold=0.1,
    drift_retrain_threshold=0.3,
)
```

| Field | Type | Default | Description |
|---|---|---|---|
| `metric` | `str` | *required* | Prometheus metric name |
| `labels` | `dict[str, str]` | `{}` | Label filters — must match exactly one series |
| `model_class` | `type[BaseModel]` | *required* | Model class to use for this metric |
| `granularity` | `str` | `"1m"` | Data resolution e.g. `"30s"`, `"1m"`, `"5m"` |
| `horizon` | `str` | `"5m"` | How far ahead to predict e.g. `"5m"`, `"1h"` |
| `lookback` | `str` | `"30m"` | Feature window size — must be > horizon |
| `cron` | `str` | `"0 */6 * * *"` | Retraining schedule as a 5-field cron string |
| `drift_finetune_threshold` | `float` | `0.1` | MAE above this triggers finetune |
| `drift_retrain_threshold` | `float` | `0.3` | MAE above this triggers full retrain |

---

## Duration strings

`granularity`, `horizon`, and `lookback` all accept duration strings:

| String | Meaning |
|---|---|
| `"30s"` | 30 seconds |
| `"5m"` | 5 minutes |
| `"1h"` | 1 hour |
| `"2d"` | 2 days |
| `"1w"` | 1 week |

:::warning [WARN] Divisibility constraint
`horizon` must be evenly divisible by `granularity`, and `lookback` must be greater than
`horizon`. Sentinel raises `ConfigValidationError` at startup if these constraints are violated.
:::

---

## Cron schedule

The `cron` field accepts standard 5-field cron syntax:

```
┌───────────── minute (0–59)
│ ┌───────────── hour (0–23)
│ │ ┌───────────── day of month (1–31)
│ │ │ ┌───────────── month (1–12)
│ │ │ │ ┌───────────── day of week (0–6, Sun=0)
│ │ │ │ │
* * * * *
```

Common examples:

```
"0 */6 * * *"   # every 6 hours
"0 2 * * *"     # every day at 02:00 UTC
"*/30 * * * *"  # every 30 minutes
"0 0 * * 0"     # every Sunday at midnight
```

---

## Multiple metrics

Watch as many metrics as you need — each gets its own model, buffer, drift monitor,
and scheduler:

```python
config = SentinelConfig(
    prometheus_url="http://localhost:9090",
    emitter_port=8080,
    watches=[
        WatchConfig(
            metric="http_request_duration_seconds",
            labels={"job": "api"},
            model_class=ExponentialSmoothingModel,
            horizon="5m",
            lookback="30m",
        ),
        WatchConfig(
            metric="node_cpu_usage_percent",
            labels={"instance": "server-01"},
            model_class=SGDRegressorModel,
            granularity="1m",
            horizon="15m",
            lookback="2h",
        ),
        WatchConfig(
            metric="db_query_latency_seconds",
            labels={"db": "postgres"},
            model_class=ARIMAModel,
            horizon="10m",
            lookback="1h",
        ),
    ]
)
```

---

## Confidence bounds

When `emit_confidence_bounds=True`, Sentinel emits two additional gauge series per metric:

```promql
http_request_duration_seconds_sentinel_predicted_lower{job="api", sentinel_horizon="5m"}
http_request_duration_seconds_sentinel_predicted_upper{job="api", sentinel_horizon="5m"}
```

:::info [INFO]
Confidence bounds are only emitted if the model's `predict()` method returns
non-null `lower_bound` and `upper_bound` arrays in its `PredictionResult`.
The built-in models do not emit bounds by default.
:::