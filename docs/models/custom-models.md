---
id: custom-models
title: Custom Models
sidebar_label: Custom Models
---

# CUSTOM MODELS

`[INFO]` Subclass `BaseModel` and implement five methods. That's all.

---

## Interface

```python
from sentinel.pipeline.models import BaseModel, PredictionResult, TrainingResult
import numpy as np

class MyModel(BaseModel):

    def fit(self, X: np.ndarray, y: np.ndarray) -> TrainingResult:
        ...

    def partial_fit(self, X: np.ndarray, y: np.ndarray) -> TrainingResult:
        ...

    def predict(self, X: np.ndarray) -> PredictionResult:
        ...

    def save(self, path: str) -> None:
        ...

    def load(self, path: str) -> None:
        ...
```

Pass your class to `WatchConfig`:

```python
WatchConfig(
    metric="my_metric",
    model_class=MyModel,
    ...
)
```

---

## Input shapes

| Method | `X` shape | `y` shape |
|---|---|---|
| `fit` | `(n_samples, n_features)` | `(n_samples,)` |
| `partial_fit` | `(n_samples, n_features)` | `(n_samples,)` |
| `predict` | `(1, n_features)` | — returns `PredictionResult` |

`n_features = n_lags + 2 + 4` where `n_lags = lookback / granularity`.

---

## PredictionResult

```python
@dataclass
class PredictionResult:
    values: np.ndarray              # shape (horizon_steps,) — required
    timestamps: np.ndarray          # filled in by Predictor — leave as np.arange(...)
    lower_bound: np.ndarray | None  # optional confidence bound
    upper_bound: np.ndarray | None  # optional confidence bound
    model_version: str | None       # filled in by Predictor — leave as None
```

---

## TrainingResult

```python
@dataclass
class TrainingResult:
    mae: float            # mean absolute error on training set
    mape: float           # mean absolute percentage error (%)
    n_samples: int        # number of training samples
    training_policy: str  # "full_retrain" or "finetune"
    extra: dict           # any extra metadata you want logged
```

---

## Fitted state

Set `self._is_fitted = True` inside `fit()` and `load()`. The registry checks
`model.is_fitted` before serving predictions.

---

## Persistence

Use `joblib.dump` / `joblib.load` — same as the built-in models:

```python
import joblib

def save(self, path: str) -> None:
    joblib.dump({
        "weights": self._weights,
        "some_param": self.some_param,
    }, path)

def load(self, path: str) -> None:
    state = joblib.load(path)
    self._weights = state["weights"]
    self.some_param = state["some_param"]
    self._is_fitted = True
```

---

## Full example — Ridge Regression

```python
import numpy as np
import joblib
from sentinel.pipeline.models import BaseModel, PredictionResult, TrainingResult
from sentinel.utils.time import parse_duration_to_steps


class RidgeRegressionModel(BaseModel):
    """
    Ridge regression (L2-regularized linear regression).
    Closed-form solution: w = (X'X + λI)^{-1} X'y
    """

    def __init__(self, granularity: str, horizon: str, lookback: str, alpha: float = 1.0):
        super().__init__(granularity, horizon, lookback)
        self.alpha = alpha
        self._weights: np.ndarray = None
        self._intercept: float = 0.0
        self._horizon_steps = parse_duration_to_steps(horizon, granularity)

    def fit(self, X: np.ndarray, y: np.ndarray) -> TrainingResult:
        X_b = np.hstack([np.ones((X.shape[0], 1)), X])
        n_features = X_b.shape[1]
        reg = self.alpha * np.eye(n_features)
        reg[0, 0] = 0  # don't regularize intercept
        self._weights = np.linalg.solve(X_b.T @ X_b + reg, X_b.T @ y)
        self._intercept = float(self._weights[0])
        self._weights = self._weights[1:]
        self._is_fitted = True

        y_pred = X_b @ np.hstack([self._intercept, self._weights])
        mae = float(np.mean(np.abs(y - y_pred)))
        mape = float(np.mean(np.abs((y - y_pred) / (y + 1e-8)))) * 100

        return TrainingResult(mae=mae, mape=mape, n_samples=len(y),
                              training_policy="full_retrain",
                              extra={"alpha": self.alpha})

    def partial_fit(self, X: np.ndarray, y: np.ndarray) -> TrainingResult:
        # Ridge has a closed form — just refit on new data
        return self.fit(X, y)

    def predict(self, X: np.ndarray) -> PredictionResult:
        if not self._is_fitted:
            raise RuntimeError("Model is not fitted yet.")
        values = []
        current = np.atleast_2d(X[0])
        for _ in range(self._horizon_steps):
            val = float(self._intercept + np.dot(current.ravel(), self._weights))
            values.append(val)
            current = np.roll(current, -1)
            current[0, -1] = val
        return PredictionResult(
            values=np.array(values),
            timestamps=np.arange(self._horizon_steps, dtype=float),
        )

    def save(self, path: str) -> None:
        joblib.dump({
            "weights": self._weights,
            "intercept": self._intercept,
            "alpha": self.alpha,
            "horizon_steps": self._horizon_steps,
        }, path)

    def load(self, path: str) -> None:
        state = joblib.load(path)
        self._weights = state["weights"]
        self._intercept = state["intercept"]
        self.alpha = state["alpha"]
        self._horizon_steps = state["horizon_steps"]
        self._is_fitted = True
```

Use it exactly like any built-in model:

```python
WatchConfig(
    metric="my_metric",
    model_class=RidgeRegressionModel,
    granularity="1m",
    horizon="5m",
    lookback="30m",
)
```

:::info [INFO] Constructor signature
Your model class must accept `granularity`, `horizon`, and `lookback` as its first
three positional arguments — Sentinel instantiates it as `MyModel(granularity, horizon, lookback)`.
Extra parameters must have defaults.
:::