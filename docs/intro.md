---
id: intro
title: Introduction
sidebar_label: Introduction
slug: /
---

# SENTINEL

`[INFO]` MLOps pipeline sitting transparently between Prometheus and Grafana.

```
Prometheus ──► SENTINEL ──► /metrics ──► Grafana
```

Sentinel scrapes your metrics, trains lightweight time-series models, and emits
predictions back as standard Prometheus metrics — so Grafana can display real and
predicted data side by side with **zero changes** to either Prometheus or Grafana.

---

## How it works

Sentinel has three internal subsystems:

### `[INGESTOR]` Data Ingestor

Pulls metrics from Prometheus on a configurable interval and maintains a sliding
window buffer per metric. Once the buffer fills the configured lookback window,
cold start training begins automatically.

### `[PIPELINE]` MLOps Pipeline

Trains one model per watched metric. After cold start, it monitors prediction drift
using a rolling MAE window. When drift crosses a threshold it triggers either a
**finetune** (low severity) or **full retrain** (high severity). All training runs
in a background thread so predictions keep serving during retraining. Every trained
model is versioned, persisted to disk, and can be rolled back.

### `[EMITTER]` Data Emitter

Exposes predictions on a `/metrics` endpoint in standard Prometheus exposition format.
Grafana scrapes it the same way it scrapes Prometheus. No plugins, no code changes
on either side.

---

## Why Sentinel?

| Problem | Sentinel's answer |
|---|---|
| Want to alert on anomalies before they happen | Emits `_sentinel_predicted` metrics Grafana can threshold on |
| Model retraining disrupts serving | Training runs in background threads; serving never stops |
| Don't want to change your Prometheus/Grafana setup | Sentinel is a transparent proxy — no config changes needed |
| Need rollback when a model degrades | Every version persisted; one call to `sentinel.rollback()` |
| Don't want to maintain sklearn/statsmodels | Zero heavyweight ML deps — pure numpy + joblib |

---

## Quick example

```python title="main.py"
from sentinel import Sentinel, SentinelConfig, WatchConfig
from sentinel.pipeline.models import ExponentialSmoothingModel

config = SentinelConfig(
    prometheus_url="http://localhost:9090",
    emitter_port=8080,
    artifact_store="./sentinel_artifacts",
    watches=[
        WatchConfig(
            metric="http_request_duration_seconds",
            labels={"job": "api"},
            model_class=ExponentialSmoothingModel,
            granularity="1m",
            horizon="5m",
            lookback="30m",
            cron="0 */6 * * *",
        )
    ]
)

Sentinel(config).start()
```

Point Grafana at `http://localhost:8080` as a Prometheus datasource. Done.

---

## Requirements

- Python `>= 3.11`
- `numpy >= 1.26.0`
- `httpx >= 0.27.0`
- `joblib >= 1.3.0`
- `prometheus-client >= 0.20.0`
- `croniter >= 2.0.0`

:::info [STATUS: ALPHA]
Sentinel is currently `v0.1.0` and under active development. The API is stable but
minor changes may occur before `v1.0.0`.
:::