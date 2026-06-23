# Module 06 — Security & Hardening

**Tag:** SECURITY | **Priority:** 🟠 High | **Estimated time:** 4–5 hours study + 6–8 hours problem

---

## 📋 Checklist

- [ ] Running containers as non-root: USER directive patterns
- [ ] Read-only filesystems and tmpfs for writable scratch
- [ ] Seccomp profiles and AppArmor for LLM API containers
- [ ] Docker Content Trust and image provenance
- [ ] Secret management: never bake API keys (OpenAI, HF tokens) into images
- [ ] Network segmentation and egress filtering for inference workloads

---

## 🔧 Problem: "Harden the Inference API"

### Objective
Take the provided **insecure** LLM API container and apply a full security hardening pass. Run a Trivy scan before and after — the diff is your score.

### The Insecure Starter (intentionally bad)

```dockerfile
# insecure.Dockerfile — find and fix ALL the problems
FROM python:3.11

# Bad: runs as root
WORKDIR /app

# Bad: secret baked into image
ENV OPENAI_API_KEY=sk-proj-abc123supersecret
ENV HF_TOKEN=hf_verysecrettoken123

# Bad: no pinned versions
RUN pip install fastapi uvicorn openai transformers

# Bad: copies everything including .git, secrets
COPY . .

# Bad: unnecessary capabilities implied by root
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

### Your Tasks

#### Step 1 — Audit (Before)
```bash
# Scan the insecure image
docker build -f insecure.Dockerfile -t llm-api:insecure .
trivy image llm-api:insecure > before-scan.txt

# Check if secrets are visible in layers
docker history llm-api:insecure
docker inspect llm-api:insecure | grep -i key
```

#### Step 2 — Harden

Apply ALL of the following:

1. **Non-root user** — create a dedicated `appuser` with no shell
2. **Read-only filesystem** — use `--read-only` with `tmpfs` for `/tmp`
3. **Drop capabilities** — keep only `NET_BIND_SERVICE` if binding to port < 1024, else drop all
4. **No secrets in image** — remove all `ENV` keys, inject at runtime via Docker secrets or environment
5. **Pinned base image** — use a specific digest, not `python:3.11`
6. **Proper .dockerignore** — exclude `.git`, `.env`, `*.key`, `*.pem`, `secrets/`
7. **Custom seccomp profile** — block syscalls not needed by a Python web server

#### Step 3 — Verify (After)

```bash
# Build hardened image
docker build -f hardened.Dockerfile -t llm-api:hardened .
trivy image llm-api:hardened > after-scan.txt

# Diff the scans
diff before-scan.txt after-scan.txt

# Verify non-root
docker run --rm llm-api:hardened whoami   # should NOT be root

# Verify read-only filesystem
docker run --rm --read-only llm-api:hardened touch /test  # should FAIL

# Verify no secrets in layers
docker history llm-api:hardened   # no ENV with secrets
```

### Seccomp Profile Starter

```json
{
  "defaultAction": "SCMP_ACT_ERRNO",
  "architectures": ["SCMP_ARCH_X86_64"],
  "syscalls": [
    {
      "names": [
        "read", "write", "open", "close", "stat", "fstat",
        "mmap", "mprotect", "munmap", "brk", "rt_sigaction",
        "rt_sigprocmask", "ioctl", "access", "pipe", "select",
        "sched_yield", "mremap", "msync", "mincore", "madvise",
        "shmget", "shmat", "shmctl", "dup", "dup2", "pause",
        "nanosleep", "getitimer", "alarm", "setitimer", "getpid",
        "sendfile", "socket", "connect", "accept", "sendto",
        "recvfrom", "sendmsg", "recvmsg", "shutdown", "bind",
        "listen", "getsockname", "getpeername", "socketpair",
        "setsockopt", "getsockopt", "clone", "fork", "vfork",
        "execve", "exit", "wait4", "kill", "uname", "fcntl",
        "flock", "fsync", "fdatasync", "truncate", "ftruncate",
        "getdents", "getcwd", "chdir", "rename", "mkdir", "rmdir",
        "creat", "link", "unlink", "symlink", "readlink", "chmod",
        "fchmod", "chown", "fchown", "lchown", "umask", "gettimeofday",
        "getrlimit", "getrusage", "sysinfo", "times", "ptrace",
        "getuid", "syslog", "getgid", "setuid", "setgid", "geteuid",
        "getegid", "setpgid", "getppid", "getpgrp", "setsid",
        "setreuid", "setregid", "getgroups", "setgroups",
        "setresuid", "getresuid", "setresgid", "getresgid",
        "getpgid", "setfsuid", "setfsgid", "getsid", "capget",
        "capset", "rt_sigpending", "rt_sigtimedwait", "rt_sigqueueinfo",
        "rt_sigsuspend", "sigaltstack", "utime", "mknod", "uselib",
        "personality", "ustat", "statfs", "fstatfs", "sysfs",
        "getpriority", "setpriority", "sched_setparam",
        "sched_getparam", "sched_setscheduler", "sched_getscheduler",
        "sched_get_priority_max", "sched_get_priority_min",
        "sched_rr_get_interval", "mlock", "munlock", "mlockall",
        "munlockall", "vhangup", "modify_ldt", "pivot_root",
        "prctl", "arch_prctl", "adjtimex", "setrlimit", "chroot",
        "sync", "acct", "mount", "swapon", "swapoff", "reboot",
        "sethostname", "setdomainname", "gettid", "readahead",
        "setxattr", "lsetxattr", "fsetxattr", "getxattr",
        "lgetxattr", "fgetxattr", "listxattr", "llistxattr",
        "flistxattr", "removexattr", "lremovexattr", "fremovexattr",
        "tkill", "time", "futex", "sched_setaffinity",
        "sched_getaffinity", "set_thread_area", "io_setup",
        "io_destroy", "io_getevents", "io_submit", "io_cancel",
        "get_thread_area", "lookup_dcookie", "epoll_create",
        "epoll_ctl_old", "epoll_wait_old", "remap_file_pages",
        "getdents64", "set_tid_address", "restart_syscall",
        "semtimedop", "fadvise64", "timer_create", "timer_settime",
        "timer_gettime", "timer_getoverrun", "timer_delete",
        "clock_settime", "clock_gettime", "clock_getres",
        "clock_nanosleep", "exit_group", "epoll_wait", "epoll_ctl",
        "tgkill", "utimes", "set_mempolicy", "get_mempolicy",
        "mq_open", "mq_unlink", "mq_timedsend", "mq_timedreceive",
        "mq_notify", "mq_getsetattr", "waitid", "add_key",
        "request_key", "keyctl", "ioprio_set", "ioprio_get",
        "inotify_init", "inotify_add_watch", "inotify_rm_watch",
        "openat", "mkdirat", "mknodat", "fchownat", "futimesat",
        "newfstatat", "unlinkat", "renameat", "linkat", "symlinkat",
        "readlinkat", "fchmodat", "faccessat", "pselect6",
        "ppoll", "unshare", "set_robust_list", "get_robust_list",
        "splice", "tee", "sync_file_range", "vmsplice", "move_pages",
        "utimensat", "epoll_pwait", "signalfd", "timerfd_create",
        "eventfd", "fallocate", "timerfd_settime", "timerfd_gettime",
        "accept4", "signalfd4", "eventfd2", "epoll_create1", "dup3",
        "pipe2", "inotify_init1", "preadv", "pwritev", "recvmmsg",
        "fanotify_init", "fanotify_mark", "prlimit64",
        "name_to_handle_at", "open_by_handle_at", "clock_adjtime",
        "syncfs", "sendmmsg", "setns", "getcpu", "process_vm_readv",
        "process_vm_writev", "kcmp", "finit_module", "sched_setattr",
        "sched_getattr", "renameat2", "seccomp", "getrandom",
        "memfd_create", "kexec_file_load", "bpf", "execveat",
        "userfaultfd", "membarrier", "mlock2", "copy_file_range",
        "preadv2", "pwritev2", "statx"
      ],
      "action": "SCMP_ACT_ALLOW"
    }
  ]
}
```

### Success Criteria

- [ ] Container runs as non-root (`whoami` ≠ root)
- [ ] Read-only filesystem enforced
- [ ] Zero secrets in `docker history` output
- [ ] Trivy scan shows reduced CVE count (document the diff)
- [ ] Custom seccomp profile applied without breaking the app
- [ ] `.dockerignore` excludes sensitive files

---

## 📤 Submission

Include `before-scan.txt`, `after-scan.txt`, `diff` output, and both Dockerfiles in `solutions/module-06/`.
