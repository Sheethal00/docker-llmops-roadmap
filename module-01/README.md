# Module 01 — Container Internals & Image Mastery

**Tag:** FOUNDATION | **Priority:** 🔴 Critical | **Estimated time:** 4–6 hours study + 6–8 hours problem

---

## 📋 Checklist

- [ ] Understand Union FS, overlay2, and layer caching mechanics
- [ ] Multi-stage builds to shrink ML model image sizes
- [ ] Dockerfile best practices: ARG, ENV, COPY --chown, .dockerignore
- [ ] BuildKit: cache mounts for pip/conda, secret mounts for HuggingFace tokens
- [ ] Distroless & slim base images for production LLM servers
- [ ] Image signing and vulnerability scanning (Docker Scout / Trivy)

---

## 🔧 Problem: "Slim the Beast"

### Objective
Take a naive LLM inference image and reduce it **below 2GB** using multi-stage builds, BuildKit cache mounts, and a slim base. Document each size reduction step.

### Starter Dockerfile (naive — do NOT use this in production)

```dockerfile
# naive.Dockerfile — this is your starting point, not your solution
FROM python:3.11

WORKDIR /app

RUN pip install transformers torch accelerate sentencepiece

COPY app.py .

CMD ["python", "app.py"]
```

### Starter app.py

```python
# app.py
from transformers import pipeline

def main():
    # Simple inference test
    pipe = pipeline("text-generation", model="gpt2")
    result = pipe("Docker and LLMOps are", max_new_tokens=30)
    print(result[0]["generated_text"])

if __name__ == "__main__":
    main()
```

### Your Tasks

1. **Baseline** — Build the naive Dockerfile. Record the image size with `docker images`.
2. **Stage 1 optimization** — Switch to `python:3.11-slim`. Record new size.
3. **Stage 2 optimization** — Add a `.dockerignore`. Record new size.
4. **Stage 3 optimization** — Implement multi-stage build (builder + runtime). Record new size.
5. **Stage 4 optimization** — Add BuildKit cache mount for pip. Record new size.
6. **Final check** — Run `trivy image <your-image>` and fix any CRITICAL CVEs.
7. **Document** — Fill in `solutions/module-01/SOLUTION_NOTES.md` with a size-reduction table.

### Success Criteria

- [ ] Final image is **under 2GB**
- [ ] Multi-stage build is used
- [ ] BuildKit `--mount=type=cache` is used for pip
- [ ] No CRITICAL CVEs in Trivy scan
- [ ] You can explain what each optimization did and why

### Hints

<details>
<summary>Hint 1 — BuildKit cache mount syntax</summary>

```dockerfile
# Enable BuildKit: DOCKER_BUILDKIT=1 docker build .
RUN --mount=type=cache,target=/root/.cache/pip \
    pip install transformers torch accelerate
```
</details>

<details>
<summary>Hint 2 — Multi-stage pattern</summary>

```dockerfile
FROM python:3.11-slim AS builder
# install deps here

FROM python:3.11-slim AS runtime
# copy only what you need from builder
COPY --from=builder /app /app
```
</details>

---

## 📤 Submission

Copy your files to `solutions/module-01/` and open a PR. See the PR template for what to include.
