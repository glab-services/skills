---
agent: scanner
surfaces: [service]
needs: []
priority: 3
cost: s
cap: 15
depth: standard
---

# reliability/health-shutdown

## Look for

Each service: a health and a readiness endpoint that check what they claim; graceful shutdown (stop accepting, finish in-flight work, close pools) on SIGTERM; jobs that can be interrupted and resumed.

## Real or false

A health check that always returns OK is a finding; one that calls every dependency on every probe is one too.

## Proof

The entry point and what is missing. Requests or jobs lost on deploy `high`.
