---
id: overview
title: Models Overview
sidebar_label: Overview
---

# MODELS

`[INFO]` Four built-in models. All implement the same interface. All are interchangeable.

---

## Comparison

| Model | Best for | Finetune-friendly | Seasonality | External deps |
|---|---|---|---|---|
| `LinearTrendModel` | Clear linear trends, baseline | Partial (weighted blend) | No | None |
| `ExponentialSmoothingModel` | Gradual trends, stable metrics | Yes (level/trend update) | No | None |
| `ARIMAModel` | Stationary/trend-stationary | Refits on new window | No | None |
| `SGDRegressorModel` | Continuously evolving metrics | Yes (continues from weights) | No | None |

---

## How to choose

```
Does your metric have a clear linear upward/downward trend?
  YES → LinearTrendModel (fastest, most interpretable)
  NO  ↓

Does it fluctuate around a gradually shifting mean?
  YES → ExponentialSmoothingModel (good default for most metrics)
  NO  ↓

Is it stationary or trend-stationary with autocorrelation?
  YES → ARIMAModel (handles serial correlation explicitly)
  NO  ↓

Does it evolve continuously and unpredictably?
  YES → SGDRegressorModel (online learning — never stops adapting)
```

---

## Importing models

```python
from sentinel.pipeline.models import (
    LinearTrendModel,
    ExponentialSmoothingModel,
    ARIMAModel,
    SGDRegressorModel,
)

# or the base class for custom models
from sentinel.pipeline.models import BaseModel, PredictionResult, TrainingResult
```

---

## Feature input shape

All models receive the same feature matrix built by `build_feature_matrix()`:

| Feature group | Size | Description |
|---|---|---|
| Lag features | `n_lags` | Raw values from the lookback window |
| Rolling mean | `1` | Mean of the lookback window |
| Rolling std | `1` | Std dev of the lookback window |
| Time features | `4` | `sin/cos(hour_of_day)`, `sin/cos(day_of_week)` |

`n_lags = lookback / granularity` — for `lookback="30m"` and `granularity="1m"`, that's 30 lag features.

Total feature count: `n_lags + 2 + 4 = n_lags + 6`

---

## Prediction output shape

`model.predict(X)` receives `X` of shape `(1, n_features)` and must return a
`PredictionResult` with `values` of length `horizon / granularity`.

For `horizon="5m"` and `granularity="1m"`: 5 prediction steps.

---

## All models share the same interface

```python
# fit on historical data
result: TrainingResult = model.fit(X_train, y_train)

# incremental update (finetune)
result: TrainingResult = model.partial_fit(X_recent, y_recent)

# inference
result: PredictionResult = model.predict(X_latest)

# persistence
model.save("/path/to/model.joblib")
model.load("/path/to/model.joblib")

# state check
model.is_fitted  # bool
```