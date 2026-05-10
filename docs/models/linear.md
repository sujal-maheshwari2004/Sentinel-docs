---
id: linear
title: LinearTrendModel
sidebar_label: LinearTrendModel
---

# LinearTrendModel

`[INFO]` Least-squares linear regression over lag features. Fastest model. Best baseline.

```python
from sentinel.pipeline.models import LinearTrendModel
```

---

## When to use

- Metric has a clear, consistent upward or downward trend
- You want the fastest possible training time
- You want an interpretable baseline to compare other models against
- You don't need seasonality handling

## When *not* to use

- Metric oscillates around a mean with no clear trend
- Metric has strong autocorrelation structure
- Metric changes regime suddenly and frequently

---

## How it works

Fits a linear regression model:

```
y = intercept + coeff_1 * lag_1 + coeff_2 * lag_2 + ... + coeff_n * lag_n
```

Uses `numpy.linalg.lstsq` — closed-form solution, no iterations.

For multi-step prediction (`horizon > granularity`), it rolls predictions forward:
each step's predicted value becomes the next step's most recent lag feature.

---

## Finetune behavior

`partial_fit` blends new coefficients with existing ones (weighted 70/30):

```
new_coefficients = 0.7 * old_coefficients + 0.3 * freshly_fitted_coefficients
```

This avoids catastrophic forgetting while still adapting to recent data.

---

## Usage

```python
from sentinel import WatchConfig
from sentinel.pipeline.models import LinearTrendModel

WatchConfig(
    metric="requests_per_second",
    model_class=LinearTrendModel,
    granularity="1m",
    horizon="5m",
    lookback="30m",
    ...
)
```

No extra parameters — `LinearTrendModel` is configured entirely through `WatchConfig`.

---

## Artifact format

Saved as a `joblib` dict:

```python
{
    "coefficients": np.ndarray,  # shape (n_features,)
    "intercept": float,
    "horizon_steps": int,
}
```