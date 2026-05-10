---
id: watch-config
title: WatchConfig
sidebar_label: WatchConfig
---

# WatchConfig

`[INFO]` Per-metric configuration. One `WatchConfig` per metric you want Sentinel to watch and predict.

```python
from sentinel import WatchConfig
```

---

## Signature

```python
@dataclass
class WatchConfig:
    metric: str
    labels: dict[str, str] = field(default_factory=dict)
    model_class: type[BaseModel] | None = None
    cron: str = "0 */6 * * *"
    granularity: str = "1m"
    horizon: str = "5m"
    lookback: str = "30m"
    drift_finetune_threshold: float = 0.1
    drift_retrain_threshold: float = 0.3
```

---

## Fields

### `metric`
**Type:** `str` — **Required**

Prometheus metric name. Must be a non-empty string matching an existing metric in Prometheus.

```python
metric="http_request_duration_seconds"
```

### `labels`
**Type:** `dict[str, str]` — **Default:** `{}`

Label filters as a dictionary. Used to build a Prometheus vector selector:

```python
labels={"job": "api", "status": "200"}
# builds: http_request_duration_seconds{job="api",status="200"}
```

If empty, no label filtering is applied.

### `model_class`
**Type:** `type[BaseModel]` — **Required**

The model class to use for this metric. Must be a class (not an instance) that
subclasses `BaseModel`.

```python
from sentinel.pipeline.models import ExponentialSmoothingModel
model_class=ExponentialSmoothingModel
```

### `granularity`
**Type:** `str` — **Default:** `"1m"`

Resolution of data points and predictions. Determines the step size used when
scraping Prometheus and when building prediction timestamps.

Accepted format: a number followed by `s`, `m`, `h`, `d`, or `w`.

```python
granularity="30s"  # 30-second resolution
granularity="5m"   # 5-minute resolution
```

### `horizon`
**Type:** `str` — **Default:** `"5m"`

How far ahead to predict. Must be evenly divisible by `granularity`.
`horizon / granularity` determines the number of prediction steps.

```python
horizon="15m"  # 15 steps ahead with granularity="1m"
horizon="1h"   # 12 steps ahead with granularity="5m"
```

### `lookback`
**Type:** `str` — **Default:** `"30m"`

Size of the sliding window buffer. Must be greater than `horizon`.
`lookback / granularity` determines `n_lags` — the number of lag features.

```python
lookback="2h"   # 120 lag features with granularity="1m"
lookback="1d"   # 288 lag features with granularity="5m"
```

### `cron`
**Type:** `str` — **Default:** `"0 */6 * * *"`

5-field cron expression for the scheduled retraining interval.
Retraining also fires on drift triggers independently of this schedule.

```python
cron="0 2 * * *"     # daily at 02:00 UTC
cron="*/30 * * * *"  # every 30 minutes
```

### `drift_finetune_threshold`
**Type:** `float` — **Default:** `0.1`

Rolling MAE above this value triggers a `partial_fit` (finetune).
Must be positive and less than `drift_retrain_threshold`.

### `drift_retrain_threshold`
**Type:** `float` — **Default:** `0.3`

Rolling MAE above this value triggers a full `fit` (retrain from scratch).
Must be positive and greater than `drift_finetune_threshold`.

---

## Validation

Each `WatchConfig` is validated at `Sentinel.__init__()`. Raises `ConfigValidationError` if:

- `metric` is empty
- `model_class` is `None`
- `cron` is not a valid 5-field cron string
- `granularity`, `horizon`, or `lookback` are not valid duration strings
- `horizon` is not evenly divisible by `granularity`
- `lookback` is not greater than `horizon`
- `drift_finetune_threshold >= drift_retrain_threshold`
- Either threshold is non-positive

---

## Metric key

Internally Sentinel identifies each watch by a **metric key** — the metric name plus
a sorted label fingerprint:

```python
# labels={}
"http_request_duration_seconds"

# labels={"job": "api", "env": "prod"}
'http_request_duration_seconds{env="prod",job="api"}'
```

This key is used as the directory name in `artifact_store` and as the logging prefix.