---
agent: scanner
surfaces: [containers]
needs: []
priority: 3
cost: s
cap: 15
depth: standard
---

# security/containers

## Look for

Dockerfiles and compose or Kubernetes manifests: running as root, `latest` or unpinned base images, secrets in build args or layers, `privileged`, host mounts, ports bound to all interfaces, no resource limits.

## Real or false

Development-only compose files are lower severity; say which file is used in production, when the repo shows it.

## Proof

The file and line. Secrets in layers `high`; root user `medium`.
