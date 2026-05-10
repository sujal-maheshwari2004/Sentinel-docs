---
id: installation
title: Installation
sidebar_label: Installation
---

# INSTALLATION

`[INFO]` Install Sentinel from PyPI. Requires Python 3.11 or higher.

---

## Via pip

```bash
pip install sentinel-mlops
```

## Via uv (recommended)

```bash
uv add sentinel-mlops
```

## From source

```bash
git clone https://github.com/sujal-maheshwari2004/Sentinel.git
cd Sentinel
pip install -e .
```

---

## Dependencies

Sentinel is intentionally lightweight. No sklearn, no statsmodels, no pandas.

| Package | Version | Purpose |
|---|---|---|
| `numpy` | `>= 1.26.0` | Numerical computation for all models |
| `httpx` | `>= 0.27.0` | HTTP client for Prometheus API calls |
| `joblib` | `>= 1.3.0` | Model artifact serialization |
| `prometheus-client` | `>= 0.20.0` | `/metrics` exposition server |
| `croniter` | `>= 2.0.0` | Cron schedule parsing |

---

## Verify installation

```python
import sentinel
print(sentinel.__version__)
# [OK] 0.1.0
```

Or from the shell:

```bash
python -c "import sentinel; print('[OK]', sentinel.__version__)"
```

---

## Development install

If you want to run the test suite or contribute:

```bash
git clone https://github.com/sujal-maheshwari2004/Sentinel.git
cd Sentinel
pip install -e ".[dev]"
pytest
```

Dev extras install `pytest >= 8.0.0` and `pytest-cov >= 5.0.0`.

:::warning [WARN] Python version
Sentinel uses `match` statements and `type[X]` annotations. Python 3.10 will not work.
Use `python --version` to confirm you are on 3.11+.
:::