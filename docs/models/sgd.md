---
id: sgd
title: SGDRegressorModel
sidebar_label: SGDRegressorModel
---

# SGDRegressorModel

`[INFO]` Online learning via stochastic gradient descent. Most finetune-friendly model in the pack.

```python
from sentinel.pipeline.models import SGDRegressorModel
```

---

## When to use

- Metric evolves continuously and unpredictably
- You want a model that never stops adapting
- Drift triggers are frequent — finetune cost must be low
- Examples: live user traffic, real-time error rates, streaming event counts

## When *not* to use

- Metric is very stable and well-structured (overkill — use LinearTrend)
- You need strong explainability of model parameters

---

## How it works

Implements linear regression trained via SGD:

```
ŷ = weights · X + bias
loss = (ŷ - y)²
weights -= lr * (error * X + l2 * weights)
bias    -= lr * error
```

Each training run shuffles samples and iterates for `epochs` passes.
On `partial_fit`, it continues from the current `weights` and `bias` without
reinitializing — the defining advantage over the other models.

---

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `learning_rate` | `0.01` | Step size for each gradient update |
| `epochs` | `10` | Number of passes over the training data per fit |
| `l2` | `1e-4` | L2 regularization coefficient (weight decay) |

```python
from sentinel.pipeline.models import SGDRegressorModel

class AggressiveSGD(SGDRegressorModel):
    def __init__(self, granularity, horizon, lookback):
        super().__init__(
            granularity, horizon, lookback,
            learning_rate=0.05,
            epochs=20,
            l2=1e-5,
        )

WatchConfig(model_class=AggressiveSGD, ...)
```

---

## Tuning tips

| Goal | Adjustment |
|---|---|
| Adapt faster to new patterns | Increase `learning_rate` |
| Reduce oscillation / instability | Decrease `learning_rate` |
| Prevent weights from growing large | Increase `l2` |
| Improve convergence on small datasets | Increase `epochs` |

:::warning [WARN] Learning rate sensitivity
SGD is sensitive to learning rate. If predictions become erratic after a finetune,
try lowering `learning_rate` to `0.001`. If the model is too slow to adapt,
try `0.05`.
:::

---

## Finetune behavior

`partial_fit` calls `_sgd_update()` from the current weight state — no reinitialization.
This is the only model where finetune is genuinely incremental.

For all other models, `partial_fit` either does a weighted blend (LinearTrend),
an in-place state update (ExponentialSmoothing), or a full refit (ARIMA).

---

## Artifact format

```python
{
    "weights": np.ndarray,    # shape (n_features,)
    "bias": float,
    "learning_rate": float,
    "epochs": int,
    "l2": float,
    "horizon_steps": int,
}
```