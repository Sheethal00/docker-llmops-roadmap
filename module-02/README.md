# Module 02 — Networking Deep Dive

**Tag:** CONNECTIVITY | **Priority:** 🔴 Critical | **Estimated time:** 4–5 hours study + 6–8 hours problem

---

## 📋 Checklist

- [ ] Bridge, host, macvlan, and overlay network drivers
- [ ] DNS resolution inside user-defined networks
- [ ] Exposing GPU-backed inference APIs securely (no 0.0.0.0 pitfalls)
- [ ] Inter-container communication: LLM server ↔ vector DB ↔ API gateway
- [ ] Network policies and isolation for multi-tenant LLM deployments
- [ ] Port binding, iptables rules, and traffic inspection with tcpdump

---

## 🔧 Problem: "The LLM Stack Network"

### Objective
Wire an **Ollama** inference server, a **ChromaDB** vector store, and a **FastAPI RAG app** so each is on isolated bridge networks with only the API gateway exposed externally. Verify no direct internet access from the inference container.

### Architecture to Implement

```
Internet
    │
    ▼
[FastAPI RAG App]  ← exposed on host port 8000
    │
    ├── network: frontend (FastAPI ↔ ChromaDB)
    │       └── [ChromaDB]
    │
    └── network: backend (FastAPI ↔ Ollama)
            └── [Ollama]  ← NO external port exposure
```

### Your Tasks

1. Create two user-defined bridge networks: `frontend` and `backend`
2. Run ChromaDB on `frontend` network only
3. Run Ollama on `backend` network only — **no published ports**
4. Run FastAPI app on **both** networks (it's the bridge)
5. Expose only FastAPI on host port 8000
6. Verify Ollama is unreachable from the host: `curl localhost:11434` should fail
7. Verify FastAPI can reach Ollama by name: `curl http://ollama:11434` from inside the FastAPI container
8. Verify Ollama container has no internet access (optional hardening)

### Starter docker-compose.yml

```yaml
# starter — incomplete, you need to fill in the network config
services:
  ollama:
    image: ollama/ollama
    # TODO: assign to correct network, no port exposure

  chromadb:
    image: chromadb/chroma
    # TODO: assign to correct network

  rag-api:
    build: ./rag-api
    ports:
      - "8000:8000"
    # TODO: assign to both networks

networks:
  # TODO: define your networks here
```

### Verification Commands

```bash
# Should FAIL (Ollama not exposed externally)
curl http://localhost:11434

# Should SUCCEED (FastAPI is exposed)
curl http://localhost:8000/health

# From inside the rag-api container — should SUCCEED
docker exec <rag-api-container> curl http://ollama:11434

# From inside the ollama container — should FAIL (no internet)
docker exec <ollama-container> curl https://google.com
```

### Success Criteria

- [ ] Two separate bridge networks exist
- [ ] Ollama has no published ports
- [ ] FastAPI is the only container reachable from the host
- [ ] Container DNS resolution works (services reach each other by name)
- [ ] You can explain why user-defined networks are safer than `--link`

### Hints

<details>
<summary>Hint 1 — Attaching a container to multiple networks</summary>

```yaml
services:
  rag-api:
    networks:
      - frontend
      - backend
```
</details>

<details>
<summary>Hint 2 — Blocking internet access from a container</summary>

```yaml
networks:
  backend:
    internal: true   # no routing to external networks
```
</details>

---

## 📤 Submission

Copy your `docker-compose.yml`, any app code, and verification output screenshots to `solutions/module-02/`.
