---
id: drift-detection
title: Drift Detection
sidebar_label: Drift Detection
---

# DRIFT DETECTION

`[INFO]` Sentinel continuously monitors model accuracy and retrains automatically when predictions degrade.

---

## How it works

After each prediction, Sentinel stores the predicted value and its target timestamp.
When that timestamp passes, it fetches the actual value from Prometheus and computes
the absolute error — `|predicted - actual|`.

These errors are accumulated in a rolling window (default: 60 samples per metric).
The **rolling MAE** over that window is the drift score.

```
                   ┌─────────────────────────────────────┐
   predict()  ───► │  pending_predictions[step] = (val, ts) │
                   └─────────────────────────────────────┘
                                    │
                          ts passes (real time)
                                    │
                                    ▼
                   fetch_latest() from Prometheus
                                    │
                                    ▼
                   drift_monitor.record(predicted, actual)
                                    │
                                    ▼
                   rolling_MAE = mean(|residuals|[-60:])
```

---

## Severity levels

| Condition | Severity | Action |
|---|---|---|
| `MAE < drift_finetune_threshold` | `NONE` | No action — keep serving current model |
| `drift_finetune_threshold <= MAE < drift_retrain_threshold` | `LOW` | Trigger finetune on recent data |
| `MAE >= drift_retrain_threshold` | `HIGH` | Trigger full retrain from scratch |

Default thresholds:

```python
drift_finetune_threshold = 0.1   # MAE above 0.1 → finetune
drift_retrain_threshold  = 0.3   # MAE above 0.3 → full retrain
```

---

## Configuring thresholds

Set thresholds per metric in `WatchConfig`:

```python
WatchConfig(
    metric="http_request_duration_seconds",
    model_class=ExponentialSmoothingModel,
    drift_finetune_threshold=0.05,   # tighter — finetune earlier
    drift_retrain_threshold=0.20,    # tighter — retrain earlier
    ...
)
```

:::warning [WARN] Threshold tuning
Thresholds are in the same units as your metric. For latency in seconds, `0.1` means
100ms of mean absolute error. For CPU percentage, `0.1` means 0.1% which is very tight.
Tune thresholds to match the natural variability of each metric.
:::

---

## Finetune vs full retrain

### Finetune (`LOW` drift)

Calls `model.partial_fit(X_recent, y_recent)` — continues training from existing
weights/parameters on the most recent data in the buffer. Fast. Preserves learned
patterns while adapting to recent shifts.

Best for: gradual metric drift, seasonal shifts, slow trends.

### Full retrain (`HIGH` drift)

Calls `model.fit(X_full, y_full)` from scratch on the entire buffer.
Replaces the model completely. Slower but more thorough.

Best for: step changes, metric reclassification, sudden regime shifts.

---

## Training schedule

Retraining fires on two independent triggers:

1. **Drift trigger** — whenever `drift_monitor.check()` returns `LOW` or `HIGH` severity
2. **Cron trigger** — on the configured cron schedule, regardless of drift

After any drift-triggered retrain, the drift monitor resets to zero so the next
window starts fresh.

```
 Buffer ready ──► Cold start training (once)
      │
      ▼
 Every scheduler tick (10s):
      ├─ drift severity == LOW?   ──► finetune  ──► reset drift monitor
      ├─ drift severity == HIGH?  ──► retrain   ──► reset drift monitor
      └─ cron due?                ──► retrain
```

---

## Checking current drift

```python
status = sentinel.status()
metric_status = status['http_request_duration_seconds{job="api"}']

print(metric_status['drift_mae'])          # current rolling MAE
print(metric_status['active_version_mae']) # MAE recorded at training time
```

---

## Thread safety

Drift detection runs in the emitter thread. Retraining runs in a dedicated trainer
thread dispatched by the scheduler. Both are separate from the ingestor thread.
The model registry uses `threading.RLock` for atomic model swaps so predictions
continue serving during retraining without any locking visible to the emitter.