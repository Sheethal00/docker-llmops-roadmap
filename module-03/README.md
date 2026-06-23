# Module 03 — Volumes & Persistent State

**Tag:** STORAGE | **Priority:** 🟠 High | **Estimated time:** 3–4 hours study + 5–7 hours problem

---

## 📋 Checklist

- [ ] Named volumes vs bind mounts vs tmpfs — when to use each
- [ ] Sharing model weights across containers without duplication
- [ ] Volume drivers for NFS/S3-backed model repositories
- [ ] Backup and restore strategies for vector databases (Qdrant, Weaviate)
- [ ] Checkpoint persistence for fine-tuning jobs
- [ ] Volume permissions and UID/GID mapping in rootless Docker

---

## 🔧 Problem: "Model Weight Cache"

### Objective
Create a Docker volume that caches HuggingFace model weights. Spin up **3 inference containers** sharing the same **read-only** model volume. Measure cold-start vs warm-start time. Add a backup container that snapshots the volume to a tar archive.

### Your Tasks

1. Create a named volume: `model-weights`
2. Build a **downloader container** that pulls `gpt2` weights into the volume
3. Spin up **3 inference containers** that mount the volume as **read-only** (`ro`)
4. Time the difference:
   - Cold start: no volume, model downloads fresh
   - Warm start: volume pre-populated, model loads from disk
5. Write a **backup service** in Compose that mounts the volume and tars it to `./backups/`
6. Verify permissions: inference containers should not be able to write to the volume

### Starter Structure

```
module-03/
├── downloader/
│   ├── Dockerfile
│   └── download.py      # pulls gpt2 from HuggingFace to /models
├── inference/
│   ├── Dockerfile
│   └── infer.py         # loads model from /models and runs inference
├── docker-compose.yml
└── backup.sh            # runs inside backup container
```

### docker-compose.yml skeleton

```yaml
services:
  downloader:
    build: ./downloader
    volumes:
      - model-weights:/models   # read-write for downloading

  inference-1:
    build: ./inference
    volumes:
      - model-weights:/models:ro  # read-only

  inference-2:
    build: ./inference
    volumes:
      - model-weights:/models:ro

  inference-3:
    build: ./inference
    volumes:
      - model-weights:/models:ro

  backup:
    image: alpine
    volumes:
      - model-weights:/models:ro
      - ./backups:/backups
    command: tar czf /backups/model-weights-backup.tar.gz -C /models .

volumes:
  model-weights:
```

### Timing Test

```bash
# Cold start (no volume)
time docker run --rm -e HF_HOME=/tmp python:3.11-slim \
  python -c "from transformers import pipeline; pipeline('text-generation', model='gpt2')"

# Warm start (pre-populated volume)
time docker run --rm -v model-weights:/models -e HF_HOME=/models python:3.11-slim \
  python -c "from transformers import pipeline; pipeline('text-generation', model='gpt2')"
```

### Success Criteria

- [ ] Single volume shared across 3 inference containers
- [ ] Volume mounted read-only for inference containers
- [ ] Write attempt from inference container fails: `docker exec inference-1 touch /models/test` should error
- [ ] Backup tar file created in `./backups/`
- [ ] You can explain the difference between named volumes and bind mounts

---

## 📤 Submission

Include timing output, `docker volume inspect model-weights`, and the backup tar listing in your `SOLUTION_NOTES.md`.
