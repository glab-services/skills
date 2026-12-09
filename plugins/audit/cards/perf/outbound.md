---
agent: checker
surfaces: [outbound]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# perf/outbound

## Look for

Calls to other services and APIs: no timeout (or the library's infinite default), retries without backoff or a cap, no circuit breaker on a dependency that can hang, connection pools never closed or sized at 1, new clients created per request.

## Real or false

SDK defaults count only when you have checked what they are.

## Proof

The call and the missing setting. A hang that takes the service down `critical`; otherwise `high`.
