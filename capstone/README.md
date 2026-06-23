# 🚀 Capstone Project — Production-Grade LLM Inference Platform

**Duration:** 2 weeks | **Difficulty:** Senior Engineer Level

> This is your final evaluation. It mirrors what a junior LLMOps engineer would own on day one at a real company. You pass not when it works — but when it works **and** you can explain every decision.

---

## 🎯 What You're Building

A containerized, secure, observable, and CI/CD-enabled **RAG-based chatbot platform** — from scratch.

### Final Architecture

```
                        ┌─────────────────────────────────────┐
                        │         HOST MACHINE                │
                        │                                     │
Internet ──────────────▶│ :443 [Nginx] (only exposed port)   │
                        │         │                           │
                        │    ┌────┴─────┐                     │
                        │    │ frontend │ network             │
                        │    └────┬─────┘                     │
                        │    [FastAPI RAG]                    │
                        │    │         │                      │
                        │  ┌─┴──┐  ┌──┴───┐                  │
                        │  │ DB │  │backend│ networks         │
                        │  └─┬──┘  └──┬───┘                  │
                        │ [ChromaDB] [Ollama]                 │
                        │                                     │
                        │  [Prometheus] [Grafana] [Loki]      │
                        └─────────────────────────────────────┘
```

---

## 📅 Phases

### Phase 01 — Infrastructure Design (Days 1–2)

**Deliverables:**
- [ ] Hand-drawn architecture diagram (photo is fine)
- [ ] Justify your choice of base images in writing
- [ ] Define network topology: which services communicate and why
- [ ] Write Dockerfiles for: Ollama wrapper, embedding service, FastAPI RAG API

**Requirements:**
- All Dockerfiles use multi-stage builds
- Final images under defined size targets (RAG API < 500MB, Ollama wrapper < 1GB)
- No `latest` tags anywhere — pin all base images by digest

---

### Phase 02 — Build & Optimize (Days 3–5)

**Deliverables:**
- [ ] All images built and size-verified
- [ ] BuildKit cache mounts implemented
- [ ] Shared model weight volume with 3 inference replicas
- [ ] `docker-compose.yml` with `cpu` and `gpu` profiles

**Requirements:**
```bash
# Must work from clean state in under 5 minutes (warm cache):
DOCKER_BUILDKIT=1 docker compose --profile cpu build

# Must work from absolute scratch (cold cache) in under 20 minutes:
docker system prune -af
DOCKER_BUILDKIT=1 docker compose --profile cpu build
```

---

### Phase 03 — Security Hardening (Days 6–8)

**Deliverables:**
- [ ] Trivy scan: zero CRITICAL CVEs
- [ ] `docker history` on every image: zero secrets in any layer
- [ ] All containers run as non-root
- [ ] Read-only filesystems with tmpfs where needed

**Requirements:**
```bash
# Every image must pass:
trivy image --exit-code 1 --severity CRITICAL <image>

# No secrets in layers:
docker history --no-trunc <image> | grep -iE "key|token|secret|password"
# ^ should return NOTHING

# Non-root check:
docker run --rm <image> whoami  # must NOT print "root"
```

---

### Phase 04 — Observability & Reliability (Days 9–11)

**Deliverables:**
- [ ] Prometheus + Grafana + Loki deployed via Compose
- [ ] Grafana dashboard with 6 panels (see Module 07 for required panels)
- [ ] Alert rule: fires when error rate > 1% over 5 minutes
- [ ] Runbook: `RUNBOOK.md` (see template below)

**Requirements:**
- All services have healthchecks
- `docker compose ps` shows every service as `healthy`
- Grafana loads at `:3000` with data already visible (no manual setup)

---

### Phase 05 — CI/CD & Evaluation (Days 12–14)

**Deliverables:**
- [ ] GitHub Actions pipeline: build → scan → push → deploy
- [ ] Zero-downtime rolling update demonstrated
- [ ] Load test results: 50 concurrent requests, show Grafana under load
- [ ] 20-minute demo (recorded or live)

**Load test requirement:**
```bash
# Install: pip install locust
# Your platform must handle this without errors:
locust -f locustfile.py --headless -u 50 -r 5 --run-time 2m --host http://localhost:8000
```

---

## 📦 Required Deliverables

| # | Deliverable | Where |
|---|-------------|-------|
| 1 | All Dockerfiles, Compose files, CI configs | GitHub repo |
| 2 | Architecture diagram (hand-drawn) | `capstone/architecture.jpg` |
| 3 | Trivy scan: before vs. after | `capstone/security/` |
| 4 | Grafana dashboard JSON export | `capstone/monitoring/dashboard.json` |
| 5 | Runbook (1–2 pages) | `capstone/RUNBOOK.md` |
| 6 | Load test results | `capstone/loadtest/` |
| 7 | 15-min demo (video link or live) | Add link to this README |

---

## 📋 RUNBOOK.md Template

```markdown
# LLM Inference Platform Runbook

## Architecture Overview
[Brief description]

## Common Issues & Resolution

### Inference container is stuck / not responding
1. Check logs: `docker logs <container> --tail 50`
2. Check GPU memory: `nvidia-smi`
3. Restart procedure: ...

### ChromaDB data corruption
1. ...

### High latency (P95 > 5s)
1. ...

### Out of memory (OOM killed)
1. ...

## Deployment Procedure
[Step-by-step]

## Rollback Procedure
[Step-by-step]

## Alert Runbook
### Error rate > 1%
1. ...
### GPU memory saturation
1. ...
```

---

## ✅ Pass Criteria

All of these must be true for a PASS:

| Criteria | How it's verified |
|----------|-------------------|
| Zero CRITICAL CVEs | `trivy image --exit-code 1 --severity CRITICAL` passes on all images |
| Zero hardcoded secrets | `docker history --no-trunc` shows no secrets |
| Cold start works | `docker system prune -af && docker compose up` brings up the full stack |
| Single command startup | `docker compose --profile cpu up` only — no manual steps |
| P95 latency < 2s | Load test results at 20 concurrent users |
| Zero-downtime update | Rolling update with no dropped requests (show logs) |
| Runbook is complete | All 5 sections filled, incidents have resolution steps |

---

## 🎤 Demo Script (20 minutes)

1. **Cold start (3 min):** `docker system prune -af` → `docker compose up` → everything healthy
2. **Architecture walkthrough (4 min):** Explain your network topology and security decisions
3. **Security proof (3 min):** Show Trivy scan, `docker history`, `whoami` inside containers
4. **Monitoring (4 min):** Show Grafana dashboard, fire a test alert, show Loki logs
5. **Rolling update (3 min):** Bump image version, trigger pipeline, show zero-downtime update
6. **Q&A (3 min):** Senior engineer will ask you to explain any line in your Dockerfiles

---

*Good luck. An LLMOps engineer who can't debug a stuck container at 2am is a liability. The runbook is not optional.*
