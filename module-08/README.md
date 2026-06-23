# Module 08 — CI/CD & Registry Workflows

**Tag:** AUTOMATION | **Priority:** 🟢 Medium | **Estimated time:** 3–4 hours study + 5–7 hours problem

---

## 📋 Checklist

- [ ] GitHub Actions / GitLab CI for automated Docker builds
- [ ] Multi-platform builds: `linux/amd64` + `linux/arm64` with buildx
- [ ] Private registry setup: Harbor, ECR, GHCR
- [ ] Image tagging strategies: SHA, semver, model-version
- [ ] Automated security scanning in CI pipelines
- [ ] Rollback strategies with immutable image tags

---

## 🔧 Problem: "Model Versioning Pipeline"

### Objective
Build a GitHub Actions pipeline that: builds a multi-arch LLM inference image, tags it with model name + quantization level + git SHA, scans with Trivy (fail on CRITICAL), pushes to GHCR, and triggers a rolling update. Include a rollback workflow.

### Pipeline Requirements

#### Triggers
```yaml
on:
  push:
    branches: [main]
    paths:
      - 'inference/**'
      - '.github/workflows/build.yml'
  workflow_dispatch:
    inputs:
      model_name:
        description: 'Model name (e.g. llama3-8b)'
        required: true
      quantization:
        description: 'Quantization (e.g. Q4_K_M)'
        required: true
```

#### Build Job Steps

1. Checkout code
2. Set up Docker Buildx
3. Login to GHCR
4. Generate image tags:
   - `ghcr.io/<owner>/llm-inference:<model>-<quant>-<sha>`
   - `ghcr.io/<owner>/llm-inference:latest`
5. Build multi-arch image (`linux/amd64`, `linux/arm64`)
6. Push to GHCR
7. Run Trivy scan on pushed image
8. **Fail pipeline** if any CRITICAL CVE found
9. On success: trigger deploy workflow

#### Deploy Job Steps

1. Pull new image on target server (use self-hosted runner or mock)
2. Rolling update: update one replica at a time
3. Health check between each replica update
4. On failure: automatic rollback to previous tag

#### Rollback Workflow

```yaml
# .github/workflows/rollback.yml
on:
  workflow_dispatch:
    inputs:
      target_tag:
        description: 'Tag to roll back to'
        required: true
```

### File Structure

```
module-08/
├── .github/
│   └── workflows/
│       ├── build.yml        # main CI/CD pipeline
│       └── rollback.yml     # manual rollback workflow
├── inference/
│   ├── Dockerfile           # multi-arch compatible
│   └── main.py
└── scripts/
    ├── deploy.sh            # rolling update script
    └── rollback.sh          # rollback to a given tag
```

### Starter build.yml

```yaml
name: Build & Deploy LLM Inference Image

on:
  push:
    branches: [main]

env:
  REGISTRY: ghcr.io
  IMAGE_NAME: ${{ github.repository }}/llm-inference

jobs:
  build:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Login to GHCR
        uses: docker/login-action@v3
        with:
          registry: ${{ env.REGISTRY }}
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      - name: Generate tags
        id: meta
        uses: docker/metadata-action@v5
        with:
          images: ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}
          tags: |
            # TODO: add model-name + quantization + sha tags

      - name: Build and push
        uses: docker/build-push-action@v5
        with:
          context: ./inference
          platforms: linux/amd64,linux/arm64
          push: true
          tags: ${{ steps.meta.outputs.tags }}
          cache-from: type=gha
          cache-to: type=gha,mode=max

      - name: Scan with Trivy
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: # TODO: reference the pushed image
          exit-code: 1          # fail on findings
          severity: CRITICAL
```

### Success Criteria

- [ ] Pipeline triggers on push to `main` and runs end-to-end
- [ ] Image is built for both `linux/amd64` and `linux/arm64`
- [ ] Image tagged with `<model>-<quant>-<sha>` format
- [ ] Trivy scan runs and fails the pipeline on CRITICAL CVEs
- [ ] Image pushed to GHCR and visible at `ghcr.io/<your-username>/llm-inference`
- [ ] Rollback workflow runs successfully and reverts to a previous tag
- [ ] BuildKit GHA cache is used (check Actions logs for cache hits)

### Hints

<details>
<summary>Hint — Custom tagging with metadata-action</summary>

```yaml
tags: |
  type=raw,value=${{ inputs.model_name }}-${{ inputs.quantization }}-${{ github.sha }}
  type=raw,value=latest,enable=${{ github.ref == 'refs/heads/main' }}
```
</details>

<details>
<summary>Hint — Rollback script</summary>

```bash
#!/bin/bash
TARGET_TAG=$1
docker pull ghcr.io/owner/llm-inference:$TARGET_TAG
docker stop llm-inference
docker run -d --name llm-inference ghcr.io/owner/llm-inference:$TARGET_TAG
```
</details>

---

## 📤 Submission

Include your workflow YAML files, a screenshot of a successful GitHub Actions run, the GHCR package page showing your tags, and Trivy scan output in `solutions/module-08/`.
