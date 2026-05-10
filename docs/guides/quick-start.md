---
id: quick-start
title: Quick Start
sidebar_label: Quick Start
---

# QUICK START

`[INFO]` Get Sentinel running in under 5 minutes.

---

## Prerequisites

- Prometheus running and scraping your metrics
- Python 3.11+
- `sentinel-mlops` installed (see [Installation](./installation))

---

## Step 1 — Choose a metric to watch

Pick any metric your Prometheus is already scraping. For this guide we use
`http_request_duration_seconds` with label `job="api"`.

```promql
# verify it exists in Prometheus first
http_request_duration_seconds{job="api"}
```

---

## Step 2 — Configure Sentinel

```python title="sentinel_run.py"
from sentinel import Sentinel, SentinelConfig, WatchConfig
from sentinel.pipeline.models import ExponentialSmoothingModel

config = SentinelConfig(
    prometheus_url="http://localhost:9090",  # your Prometheus URL
    emitter_port=8080,                       # port Sentinel will serve /metrics on
    artifact_store="./sentinel_artifacts",   # where models are saved to disk
    watches=[
        WatchConfig(
            metric="http_request_duration_seconds",
            labels={"job": "api"},
            model_class=ExponentialSmoothingModel,
            granularity="1m",   # data resolution
            horizon="5m",       # how far ahead to predict
            lookback="30m",     # training window size
            cron="0 */6 * * *", # retrain every 6 hours
        )
    ]
)
```

---

## Step 3 — Start Sentinel

```python title="sentinel_run.py"
sentinel = Sentinel(config)
sentinel.start()  # blocks — Ctrl+C to stop
```

Expected output:

```
2024-01-01T00:00:00 | INFO     | sentinel.core | Sentinel starting...
2024-01-01T00:00:00 | INFO     | sentinel.core | Sentinel running. Watching 1 metric(s). Emitting on port 8080.
2024-01-01T00:00:10 | INFO     | sentinel.pipeline.scheduler | [...] buffer ready, triggering cold start training
2024-01-01T00:00:10 | INFO     | sentinel.pipeline.trainer | [...] training complete — version=v1 policy=full_retrain mae=0.0042
```

---

## Step 4 — Add Grafana datasource

In Grafana, add a second Prometheus datasource pointing to Sentinel:

```
URL: http://localhost:8080
```

---

## Step 5 — Query predictions

On any Grafana panel, add a second query using the Sentinel datasource:

```promql
# Original metric
http_request_duration_seconds{job="api"}

# Sentinel prediction (next 5 minutes)
http_request_duration_seconds_sentinel_predicted{job="api", sentinel_horizon="5m"}
```

Both series appear on the same panel as overlapping lines.

---

## Check status

At any time you can inspect what Sentinel is doing:

```python
status = sentinel.status()
# {
#   'http_request_duration_seconds{job="api"}': {
#     'ready': True,
#     'active_version': 'v1',
#     'active_version_mae': 0.0042,
#     'drift_mae': 0.0031,
#     'buffer_fill': 1.0
#   }
# }
```

---

## Rollback a model

If a newly trained model is performing worse:

```python
sentinel.rollback(
    metric="http_request_duration_seconds",
    labels={"job": "api"}
)
# [INFO] rollback complete — now serving v1
```

:::info [INFO] Cold start time
Sentinel needs to fill its buffer before training can begin. With `lookback="30m"` and
`granularity="1m"`, that's 30 data points. On first run this takes ~30 minutes unless
Prometheus has historical data to backfill from.
:::