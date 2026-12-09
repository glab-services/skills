---
agent: deep-checker
surfaces: [always]
needs: [multi-repo]
priority: 1
cost: l
cap: 15
depth: quick
---

# product/contracts

## Look for

Every interface between two repos of the product: HTTP APIs, events and queues, shared tables, files, webhooks between services. For each, compare what the producer sends with what the consumer reads:
- a field renamed, removed or retyped on one side only;
- a required field the producer can omit, or `null` the consumer does not handle;
- enums with a value one side does not know;
- versions or paths that no longer match.

## Real or false

Follow both sides to the code that builds and parses the message, not to a schema file alone. A tolerant reader that ignores an extra field is fine; a strict one that fails on it is not.

## Proof

Both ends: producer `file:line` and consumer `file:line`, in `detail`. A mismatch that breaks a main flow `high`; data silently dropped or misread `critical`.
