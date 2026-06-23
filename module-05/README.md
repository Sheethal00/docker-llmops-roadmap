# Module 05 — Docker Compose for LLM Stacks

**Tag:** ORCHESTRATION | **Priority:** 🟠 High | **Estimated time:** 4–5 hours study + 7–9 hours problem

---

## 📋 Checklist

- [ ] Compose profiles: dev / staging / gpu / cpu-only
- [ ] `depends_on` with healthcheck conditions for startup ordering
- [ ] Environment variable management: .env files, Docker secrets
- [ ] Resource limits: cpus, memory, GPU reservations
- [ ] Horizontal scaling with `--scale` and load balancing
- [ ] Compose Watch for live-reload during LLM app development

---

## 🔧 Problem: "Full RAG Stack Compose"

### Objective
Write a production-quality `docker-compose.yml` for a complete RAG stack. The **same file** must work on a laptop (CPU profile) and a GPU server (GPU profile).

### Stack to Orchestrate

| Service | Image | Role |
|---------|-------|------|
| `ollama` | `ollama/ollama` | LLM inference |
| `chromadb` | `chromadb/chroma` | Vector store |
| `rag-api` | (your build) | LangChain RAG endpoint |
| `nginx` | `nginx:alpine` | Reverse proxy / rate limiter |
| `prometheus` | `prom/prometheus` | Metrics collection |
| `grafana` | `grafana/grafana` | Metrics dashboard |

### Requirements

#### Profiles
```
cpu     → ollama runs CPU-only (for laptops)
gpu     → ollama runs with NVIDIA GPU
monitor → adds prometheus + grafana
```

#### Healthchecks
Every service must have a healthcheck. Startup order must be enforced:
```
chromadb → healthy → rag-api starts
ollama   → healthy → rag-api starts
rag-api  → healthy → nginx starts
```

#### Secrets & Environment
- No secrets in the Compose file or image
- Use a `.env` file for non-secret config
- Use Docker secrets for any API keys

#### Resource Limits
```yaml
# Example — apply appropriate limits to each service
deploy:
  resources:
    limits:
      cpus: "2"
      memory: 4G
```

### File Structure

```
module-05/
├── docker-compose.yml      # main file with all profiles
├── .env.example            # template (never commit real .env)
├── nginx/
│   └── nginx.conf          # reverse proxy config
├── prometheus/
│   └── prometheus.yml      # scrape config
├── grafana/
│   └── datasources.yml     # auto-provisioned datasource
└── rag-api/
    ├── Dockerfile
    └── main.py             # FastAPI + LangChain RAG
```

### Verification

```bash
# Laptop (CPU only)
docker compose --profile cpu up

# GPU server (full stack + monitoring)
docker compose --profile gpu --profile monitor up

# Scale RAG API to 3 replicas
docker compose --profile cpu up --scale rag-api=3

# Check all healthchecks are passing
docker compose ps
```

### Success Criteria

- [ ] Single `docker-compose.yml` works with both `cpu` and `gpu` profiles
- [ ] All services have working healthchecks
- [ ] `depends_on` with `condition: service_healthy` is used
- [ ] No secrets in any file committed to git (`.gitignore` has `.env`)
- [ ] `docker compose ps` shows all services as `healthy`
- [ ] Grafana loads at `http://localhost:3000` with prometheus datasource

### Hints

<details>
<summary>Hint — depends_on with health condition</summary>

```yaml
rag-api:
  depends_on:
    chromadb:
      condition: service_healthy
    ollama:
      condition: service_healthy
```
</details>

<details>
<summary>Hint — Ollama healthcheck</summary>

```yaml
ollama:
  healthcheck:
    test: ["CMD", "curl", "-f", "http://localhost:11434/api/tags"]
    interval: 10s
    timeout: 5s
    retries: 5
    start_period: 30s
```
</details>

---

## 📤 Submission

Include your full `docker-compose.yml`, `docker compose ps` output, and a screenshot of Grafana loading in `solutions/module-05/`.
