# Module 04 — GPU & Hardware Passthrough

**Tag:** COMPUTE | **Priority:** 🟣 Critical for LLMOps | **Estimated time:** 4–5 hours study + 8–10 hours problem

---

## 📋 Checklist

- [ ] NVIDIA Container Toolkit: installation, runtime config, CDI
- [ ] `--gpus all` vs `--gpus device=0` — resource partitioning
- [ ] MIG (Multi-Instance GPU) slicing for concurrent inference
- [ ] CPU-only fallback patterns for testing without GPU
- [ ] Monitoring GPU utilization inside containers (nvtop, nvidia-smi)
- [ ] CUDA version pinning and compatibility matrix

---

## 🔧 Problem: "GPU Slicing Challenge"

### Objective
Run **4 concurrent llama.cpp inference containers**, each limited to **25% GPU** via time-slicing or MIG. Build a health-check script that alerts when any container's GPU memory exceeds its quota. Include a CPU-fallback Compose profile.

### Prerequisites

```bash
# Verify NVIDIA Container Toolkit is installed
docker run --rm --gpus all nvidia/cuda:12.1-base-ubuntu22.04 nvidia-smi

# Should print your GPU info. If not, install the toolkit first:
# https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html
```

### Your Tasks

#### Part A — GPU Profile (requires NVIDIA GPU)

1. Configure GPU time-slicing (4 slices) via `nvidia-smi` or MIG
2. Write a `docker-compose.gpu.yml` with 4 llama.cpp containers
3. Each container gets `device_requests` for 1 GPU slice
4. Verify all 4 run concurrently: `nvidia-smi` should show 4 processes

#### Part B — Health Check Script

Write `gpu-monitor.sh` that:
- Runs every 30 seconds
- Checks GPU memory per container using `nvidia-smi`
- Prints a WARNING if any container exceeds its quota
- Exits with code 1 if any container exceeds 110% of quota (alerting)

#### Part C — CPU Fallback Profile (no GPU needed)

Write a `docker-compose.cpu.yml` (or use Compose profiles) where the same stack runs using `llama.cpp` CPU inference. This is your local dev profile.

### Compose Structure

```yaml
# docker-compose.yml with profiles
services:
  llm-1:
    image: ghcr.io/ggerganov/llama.cpp:server
    profiles: ["gpu"]
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: 1
              capabilities: [gpu]

  llm-1-cpu:
    image: ghcr.io/ggerganov/llama.cpp:server-cpu
    profiles: ["cpu"]
    # no GPU reservation

# Run GPU profile:  docker compose --profile gpu up
# Run CPU profile:  docker compose --profile cpu up
```

### gpu-monitor.sh skeleton

```bash
#!/bin/bash
QUOTA_MB=2000  # 25% of 8GB GPU = 2GB per container

while true; do
  echo "=== GPU Memory Check $(date) ==="
  # TODO: use nvidia-smi to get per-process memory
  # TODO: compare against QUOTA_MB
  # TODO: print WARNING or OK per container
  sleep 30
done
```

### Success Criteria

- [ ] 4 containers run concurrently with GPU access
- [ ] `nvidia-smi` shows 4 separate processes
- [ ] `gpu-monitor.sh` correctly identifies quota breaches
- [ ] CPU fallback profile starts without GPU
- [ ] You can explain the difference between MIG and time-slicing

### No GPU? No Problem

If you don't have a GPU available right now, complete Part C (CPU profile) fully and document Parts A & B with the commands you *would* run. You'll test A & B during the capstone project.

---

## 📤 Submission

Include `nvidia-smi` output (or CPU-only proof), your Compose files, and the monitor script in `solutions/module-04/`.
