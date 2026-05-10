---
id: exponential-smoothing
title: ExponentialSmoothingModel
sidebar_label: ExponentialSmoothingModel
---

# ExponentialSmoothingModel

`[INFO]` Holt's double exponential smoothing. Handles level and trend. Good default for most metrics.

```python
from sentinel.pipeline.models import ExponentialSmoothingModel
```

---

## When to use

- Metric drifts gradually up or down over time
- You want lightweight, interpretable forecasts
- Metric has no strong weekly/daily seasonality
- Good general-purpose default if you're unsure which model to use

## When *not* to use

- Metric has strong hourly or daily seasonality (use ARIMA instead)
- Metric changes abruptly and frequently (use SGDRegressorModel instead)

---

## How it works

Implements Holt's method — tracks two components updated at each timestep:

- **Level** (`l_t`): smoothed estimate of the current value
- **Trend** (`b_t`): smoothed estimate of the current slope

```
l_t = α * y_t + (1 - α) * (l_{t-1} + b_{t-1})
b_t = β * (l_t - l_{t-1}) + (1 - β) * b_{t-1}
```

Forecast for step `h` ahead:

```
ŷ_{t+h} = l_t + h * b_t
```

---

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `alpha` | `0.3` | Level smoothing factor (0–1). Higher = more weight on recent values |
| `beta` | `0.1` | Trend smoothing factor (0–1). Higher = trend adapts faster |

```python
from sentinel.pipeline.models import ExponentialSmoothingModel

# Custom alpha/beta — subclass or modify after instantiation
model = ExponentialSmoothingModel(
    granularity="1m",
    horizon="5m",
    lookback="30m",
    alpha=0.5,
    beta=0.2,
)
```

To use custom parameters with `WatchConfig`, subclass:

```python
class FastAdaptSmoothing(ExponentialSmoothingModel):
    def __init__(self, granularity, horizon, lookback):
        super().__init__(granularity, horizon, lookback, alpha=0.5, beta=0.2)

WatchConfig(model_class=FastAdaptSmoothing, ...)
```

---

## Finetune behavior

`partial_fit` continues updating level and trend from their current state on each
incoming value. No reinitialization — the model adapts in-place.

---

## Artifact format

```python
{
    "level": float,
    "trend": float,
    "alpha": float,
    "beta": float,
    "horizon_steps": int,
}
```