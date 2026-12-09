---
agent: checker
surfaces: [webhooks, jobs, money]
needs: []
priority: 1
cost: m
cap: 15
depth: standard
---

# logic/idempotency

## Look for

Anything that can be delivered or retried twice: webhooks, queue consumers, scheduled jobs, client retries on payment and order endpoints. Look for handlers that apply the effect again on a second delivery: no idempotency key, no dedupe table, no unique constraint on the event id.

## Real or false

Effects that are naturally idempotent (set a value, upsert by key) are fine; name why.

## Proof

The handler and the effect applied twice. Money moved twice `critical`; duplicate emails `low`.
