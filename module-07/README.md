# Module 07 — Observability & Debugging

**Tag:** MONITORING | **Priority:** 🟠 High | **Estimated time:** 4–5 hours study + 7–9 hours problem

---

## 📋 Checklist

- [ ] Structured logging: JSON log drivers, Fluentd, Loki
- [ ] Exposing Prometheus metrics from inference containers
- [ ] cAdvisor for container resource metrics
- [ ] `docker stats`, `exec`, `inspect`, `events` for live debugging
- [ ] Distributed tracing with OpenTelemetry in LLM pipelines
- [ ] Log rotation and retention policies in production

---

## 🔧 Problem: "LLM Observability Stack"

### Objective
Instrument an Ollama container to emit **token throughput and latency metrics** to Prometheus. Build a Grafana dashboard showing key SLIs. Set up Loki for log aggregation with alerting on error spikes.

### Target Architecture

```
[Ollama] ──metrics──▶ [Prometheus] ──query──▶ [Grafana]
   │                                               │
   └──logs──▶ [Promtail] ──push──▶ [Loki] ──────▶┘
```

### Your Tasks

#### Part A — Metrics

1. Deploy an Ollama-compatible inference API that exposes `/metrics` in Prometheus format
2. Configure Prometheus to scrape it every 15 seconds
3. The metrics endpoint must expose:
   - `llm_requests_total` (counter)
   - `llm_request_duration_seconds` (histogram with P50/P95/P99 buckets)
   - `llm_tokens_generated_total` (counter)
   - `llm_active_requests` (gauge)

#### Part B — Grafana Dashboard

Build a dashboard with these panels:
- Requests per second (rate over 5m)
- Latency P50 / P95 / P99
- Tokens generated per second
- Active requests (gauge)
- Container CPU and memory (from cAdvisor)
- Error rate (% of 5xx responses)

#### Part C — Log Aggregation

1. Configure Ollama container to use JSON log driver
2. Deploy Promtail to collect Docker logs
3. Push to Loki
4. Create a Grafana alert: fire if error rate > 1% over 5 minutes

### Starter FastAPI metrics wrapper

```python
# metrics_server.py
from fastapi import FastAPI, Request
from prometheus_client import Counter, Histogram, Gauge, generate_latest, CONTENT_TYPE_LATEST
from fastapi.responses import Response
import time
import httpx

app = FastAPI()

REQUEST_COUNT = Counter("llm_requests_total", "Total LLM requests", ["method", "status"])
REQUEST_LATENCY = Histogram(
    "llm_request_duration_seconds",
    "LLM request latency",
    buckets=[0.1, 0.5, 1.0, 2.0, 5.0, 10.0, 30.0]
)
TOKENS_GENERATED = Counter("llm_tokens_generated_total", "Total tokens generated")
ACTIVE_REQUESTS = Gauge("llm_active_requests", "Active LLM requests")

OLLAMA_URL = "http://ollama:11434"

@app.get("/metrics")
async def metrics():
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)

@app.post("/api/generate")
async def generate(request: Request):
    body = await request.json()
    ACTIVE_REQUESTS.inc()
    start = time.time()
    try:
        async with httpx.AsyncClient(timeout=60) as client:
            resp = await client.post(f"{OLLAMA_URL}/api/generate", json=body)
        duration = time.time() - start
        REQUEST_LATENCY.observe(duration)
        REQUEST_COUNT.labels(method="generate", status=str(resp.status_code)).inc()
        data = resp.json()
        if "eval_count" in data:
            TOKENS_GENERATED.inc(data["eval_count"])
        return data
    finally:
        ACTIVE_REQUESTS.dec()
```

### Prometheus config starter

```yaml
# prometheus/prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: "llm-api"
    static_configs:
      - targets: ["llm-metrics:8000"]

  - job_name: "cadvisor"
    static_configs:
      - targets: ["cadvisor:8080"]
```

### docker-compose.yml skeleton

```yaml
services:
  ollama:
    image: ollama/ollama
    # ...

  llm-metrics:
    build: .
    ports:
      - "8000:8000"
    # your metrics wrapper

  prometheus:
    image: prom/prometheus
    volumes:
      - ./prometheus/prometheus.yml:/etc/prometheus/prometheus.yml

  grafana:
    image: grafana/grafana
    ports:
      - "3000:3000"
    # ...

  cadvisor:
    image: gcr.io/cadvisor/cadvisor
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
      - /sys:/sys:ro
      - /var/lib/docker/:/var/lib/docker:ro

  loki:
    image: grafana/loki

  promtail:
    image: grafana/promtail
    # ...
```

### Success Criteria

- [ ] `/metrics` endpoint returns valid Prometheus exposition format
- [ ] Prometheus scrapes metrics successfully (`http://localhost:9090/targets` shows UP)
- [ ] Grafana dashboard has all 6 panels
- [ ] Loki receives logs from the Ollama container
- [ ] Alert rule fires when error rate exceeds threshold (test by sending bad requests)
- [ ] cAdvisor shows container CPU/memory in Grafana

---

## 📤 Submission

Include Grafana dashboard JSON export, Prometheus config, alert rules, and a screenshot of the dashboard under load in `solutions/module-07/`.
