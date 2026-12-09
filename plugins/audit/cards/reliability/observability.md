---
agent: checker
surfaces: [service]
needs: []
priority: 3
cost: m
cap: 15
depth: standard
---

# reliability/observability

## Look for

Logs, metrics and alerts on the paths that matter (money, auth, data writes): failures not logged or not alerted; errors logged without context to find them; personal data, tokens or full card numbers in logs; no request id carried across services.

## Real or false

Personal data in logs is a security matter too: report it here once, with `severity` by what it exposes.

## Proof

The path and what is missing or leaked. Secrets or card data in logs `critical`; a silent failure on a money path `high`.
