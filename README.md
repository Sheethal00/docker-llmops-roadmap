# 🐳 Docker for LLMOps — Complete Training Roadmap

> A structured 6-week curriculum to take a Docker-familiar engineer to **industry-ready LLMOps practitioner**.  
> Built by a Senior DevOps Engineer. Evaluated problem-by-problem with AI feedback.

---

## 📐 Structure

```
docker-llmops-roadmap/
├── module-01/   Container Internals & Image Mastery
├── module-02/   Networking Deep Dive
├── module-03/   Volumes & Persistent State
├── module-04/   GPU & Hardware Passthrough
├── module-05/   Docker Compose for LLM Stacks
├── module-06/   Security & Hardening
├── module-07/   Observability & Debugging
├── module-08/   CI/CD & Registry Workflows
├── capstone/    Production-Grade LLM Inference Platform
└── solutions/   Your submissions go here
```

---

## 🗺️ 6-Week Learning Plan

| Week | Modules | Focus |
|------|---------|-------|
| 1 | M1 + M2 | Image internals, networking fundamentals |
| 2 | M3 + M4 | Volumes, GPU passthrough |
| 3 | M5 | Docker Compose, full LLM stacks |
| 4 | M6 | Security hardening |
| 5 | M7 + M8 | Observability, CI/CD pipelines |
| 6 | Capstone | Build, secure, and ship a production platform |

---

## 📚 Recommended Resources

| Module | Primary Resource |
|--------|-----------------|
| M1–M3 | [Docker Official Docs](https://docs.docker.com/get-started/) |
| M1–M5 | [Bret Fisher — Docker Mastery (Udemy)](https://www.udemy.com/course/docker-mastery/) |
| M1–M3 | [TechWorld with Nana (YouTube)](https://www.youtube.com/@TechWorldwithNana) |
| M4 | [NVIDIA Container Toolkit Docs](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/index.html) |
| M6 | [Trivy Docs](https://trivy.dev/) + [Docker Security Best Practices](https://docs.docker.com/develop/security-best-practices/) |
| M7 | [Prometheus Docs](https://prometheus.io/docs/) + [Grafana Docs](https://grafana.com/docs/) |
| M8 | [GitHub Actions Docs](https://docs.github.com/en/actions) |
| All | [Operational AI with Docker — Docker Captain Book (2026)](https://docs.docker.com/get-started/resources/) |

---

## 🔁 How to Submit Solutions for Evaluation

1. Solve the problem in `module-XX/`
2. Copy your solution files into `solutions/module-XX/`
3. Add a `SOLUTION_NOTES.md` explaining your approach
4. Open a Pull Request using the provided PR template
5. Paste the PR content into Claude for line-by-line evaluation

---

## 🏁 Capstone Project

See [`capstone/README.md`](./capstone/README.md) for the full 2-week project brief.

**Pass criteria:** Zero CRITICAL CVEs · Zero hardcoded secrets · `docker compose up` cold starts the entire stack · P95 inference latency < 2s under 20 concurrent users.

---

## 📊 Progress Tracker

| Module | Status | Score |
|--------|--------|-------|
| Module 01 — Image Mastery | ⬜ Not started | — |
| Module 02 — Networking | ⬜ Not started | — |
| Module 03 — Volumes | ⬜ Not started | — |
| Module 04 — GPU Passthrough | ⬜ Not started | — |
| Module 05 — Docker Compose | ⬜ Not started | — |
| Module 06 — Security | ⬜ Not started | — |
| Module 07 — Observability | ⬜ Not started | — |
| Module 08 — CI/CD | ⬜ Not started | — |
| Capstone Project | ⬜ Not started | — |

> Update this table as you complete each module. Change ⬜ to ✅ when passed.

---

*Curriculum designed for engineers targeting LLMOps roles. Evaluation powered by Claude (Anthropic).*
