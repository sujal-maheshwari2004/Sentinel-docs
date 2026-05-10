---
id: arima
title: ARIMAModel
sidebar_label: ARIMAModel
---

# ARIMAModel

`[INFO]` ARIMA(p, d, q) implemented from scratch with no external dependencies.

```python
from sentinel.pipeline.models import ARIMAModel
```

---

## When to use

- Metric is stationary or trend-stationary
- Metric shows autocorrelation (current value depends on recent past values)
- You've seen ExponentialSmoothingModel underfit residual autocorrelation
- Examples: network packet rates, queue depths, database connection counts

## When *not* to use

- Metric is highly non-stationary with irregular jumps
- You need very fast finetune (ARIMA refits fully on `partial_fit`)

---

## How it works

Implements ARIMA(p, d, q):

1. **Differencing** (`d` times): removes trend by computing successive differences
2. **AR(p)**: autoregressive component — fits `p` lag coefficients via `lstsq`
3. **MA(q)**: moving average correction — fits `q` residual lag coefficients

Forecasting rolls the AR + MA forward for each horizon step.
Future residuals are assumed zero (standard ARIMA convention).

---

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `p` | `3` | Autoregressive order — number of lag terms |
| `d` | `1` | Differencing order — 1 removes linear trend, 2 removes quadratic |
| `q` | `1` | Moving average order — number of residual lag terms |

```python
from sentinel.pipeline.models import ARIMAModel

class MyARIMA(ARIMAModel):
    def __init__(self, granularity, horizon, lookback):
        super().__init__(granularity, horizon, lookback, p=5, d=1, q=2)

WatchConfig(model_class=MyARIMA, ...)
```

---

## Choosing p, d, q

| Symptom | Suggestion |
|---|---|
| Metric has a clear upward/downward drift | `d=1` (first difference removes linear trend) |
| Metric is already stationary | `d=0` |
| ACF cuts off sharply after `k` lags | `q=k` |
| PACF cuts off sharply after `k` lags | `p=k` |
| Unsure | Start with `p=3, d=1, q=1` (the default) |

---

## Finetune behavior

`partial_fit` performs a full refit on the new data window — ARIMA's state is
not easily updated incrementally. The fitted parameters (`p`, `d`, `q`) are preserved.

---

## Artifact format

```python
{
    "ar_coeffs": np.ndarray,      # shape (p,)
    "ma_coeffs": np.ndarray,      # shape (q,)
    "diff_init": list[np.ndarray], # values needed to invert differencing
    "residuals": np.ndarray,
    "p": int,
    "d": int,
    "q": int,
    "horizon_steps": int,
}
```