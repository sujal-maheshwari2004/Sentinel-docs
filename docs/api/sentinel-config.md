---
id: sentinel-config
title: SentinelConfig
sidebar_label: SentinelConfig
---

# SentinelConfig

`[INFO]` Top-level configuration dataclass. Passed directly to `Sentinel(config)`.

```python
from sentinel import SentinelConfig
```

---

## Signature

```python
@dataclass
class SentinelConfig:
    prometheus_url: str = "http://localhost:9090"
    emitter_port: int = 8080
    artifact_store: str = "./sentinel_artifacts"
    max_versions_per_metric: int = 5
    watches: list[WatchConfig] = field(default_factory=list)
    scrape_timeout: int = 10
    emit_confidence_bounds: bool = False
```

---

## Fields

### `prometheus_url`
**Type:** `str` — **Default:** `"http://localhost:9090"`

URL of your Prometheus instance. Sentinel pings `{prometheus_url}/-/healthy` at startup
and raises `RuntimeError` if unreachable.

```python
prometheus_url="http://prometheus.internal:9090"
```

### `emitter_port`
**Type:** `int` — **Default:** `8080`

Port Sentinel's `/metrics` HTTP server listens on. Must be a valid port number (1–65535).
Point Grafana's Prometheus datasource at this port.

```python
emitter_port=9091
```

### `artifact_store`
**Type:** `str` — **Default:** `"./sentinel_artifacts"`

Directory where trained model artifacts are persisted. Created automatically if it doesn't exist.
One subdirectory per metric key, one subdirectory per version.

```python
artifact_store="/var/lib/sentinel/artifacts"
```

### `max_versions_per_metric`
**Type:** `int` — **Default:** `5`

Maximum number of model versions retained per metric. When this limit is exceeded, the
oldest retired versions are pruned (artifact files deleted). Active and rolled-back versions
are never pruned.

```python
max_versions_per_metric=10
```

### `scrape_timeout`
**Type:** `int` — **Default:** `10`

HTTP timeout in seconds for Prometheus API requests. Applies to both
`/api/v1/query` and `/api/v1/query_range` calls.

```python
scrape_timeout=30  # for slow Prometheus instances
```

### `emit_confidence_bounds`
**Type:** `bool` — **Default:** `False`

When `True`, emits two extra gauge series per metric:
- `{metric}_sentinel_predicted_lower`
- `{metric}_sentinel_predicted_upper`

These are only populated if the model's `predict()` returns non-null `lower_bound`
and `upper_bound` in its `PredictionResult`. The built-in models do not populate bounds
by default.

### `watches`
**Type:** `list[WatchConfig]` — **Default:** `[]`

List of `WatchConfig` instances, one per metric to watch. Must be non-empty — Sentinel
raises `ConfigValidationError` at startup if this list is empty.

---

## Validation

`SentinelConfig` is validated at `Sentinel.__init__()` via `validate_sentinel_config()`.
Invalid config raises `ConfigValidationError` immediately — before any threads start.

Validation checks:
- `prometheus_url` is non-empty
- `emitter_port` is in range 1–65535
- `max_versions_per_metric >= 1`
- `watches` is non-empty
- Every `WatchConfig` in `watches` passes its own validation