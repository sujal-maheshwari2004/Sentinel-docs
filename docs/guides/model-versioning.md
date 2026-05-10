---
id: model-versioning
title: Model Versioning
sidebar_label: Model Versioning
---

# MODEL VERSIONING

`[INFO]` Every training run produces a versioned, persisted artifact. Models can be rolled back at any time.

---

## How versioning works

Every time Sentinel trains a model — cold start, drift-triggered, or cron-triggered —
it produces a new `ModelVersion` record and saves the serialized model to disk.

```
artifact_store/
  http_request_duration_seconds{job="api"}/
    versions.json          ← version index
    v1/
      model.joblib         ← serialized model
    v2/
      model.joblib
    v3/
      model.joblib         ← active
```

The `versions.json` index tracks all versions and which is currently active:

```json
[
  { "version_id": "v1", "status": "retired", "mae": 0.0081, ... },
  { "version_id": "v2", "status": "retired", "mae": 0.0054, ... },
  { "version_id": "v3", "status": "active",  "mae": 0.0042, ... }
]
```

---

## Version metadata

Each `ModelVersion` record stores:

| Field | Description |
|---|---|
| `version_id` | `"v1"`, `"v2"`, ... auto-incrementing |
| `metric_key` | Metric name + label fingerprint |
| `model_class` | Class name e.g. `"ExponentialSmoothingModel"` |
| `trained_at` | ISO8601 UTC timestamp |
| `training_policy` | `"full_retrain"` or `"finetune"` |
| `drift_score_at_trigger` | Rolling MAE at the time training was triggered |
| `mae` | Validation MAE of this version |
| `mape` | Validation MAPE (%) of this version |
| `n_samples` | Number of training samples used |
| `artifact_path` | Absolute path to the `.joblib` file |
| `status` | `"active"`, `"retired"`, or `"rolled_back"` |

---

## Rollback

Roll back a metric to its previous stable version:

```python
sentinel = Sentinel(config)
sentinel.start()

# later, if v3 is underperforming:
success = sentinel.rollback(
    metric="http_request_duration_seconds",
    labels={"job": "api"}
)

if success:
    print("[OK] Rolled back to previous version")
else:
    print("[WARN] No previous version to roll back to")
```

Rollback is atomic — the model registry swaps the in-memory model reference
under a lock. Prediction serving does not pause.

---

## Pruning

Sentinel retains at most `max_versions_per_metric` versions per metric (default: `5`).
When this limit is exceeded, the oldest **retired** versions are pruned — their
`.joblib` artifact and directory are deleted.

Active and rolled-back versions are never pruned.

```python
config = SentinelConfig(
    max_versions_per_metric=10,  # keep more history
    ...
)
```

---

## Restart recovery

On restart, Sentinel automatically restores the last active model from disk:

```
[INIT] Checking artifact store for http_request_duration_seconds{job="api"}...
[INFO] Restored model version v3 from disk — predictions resume immediately
```

This means predictions resume without waiting for a cold start buffer fill and retrain.
The restored model serves until the next scheduled or drift-triggered retrain.

---

## Checking version status

```python
status = sentinel.status()

for metric_key, info in status.items():
    print(f"{metric_key}")
    print(f"  active version : {info['active_version']}")
    print(f"  version MAE    : {info['active_version_mae']:.4f}")
    print(f"  current drift  : {info['drift_mae']:.4f}")
    print(f"  buffer fill    : {info['buffer_fill']:.0%}")
    print(f"  ready          : {info['ready']}")
```

:::info [INFO] Version IDs after rollback
After a rollback, the next training run produces `v4` (or whichever is next in
sequence) — version IDs are never reused. The rolled-back version's status stays
`"rolled_back"` in the index permanently.
:::