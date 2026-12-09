---
agent: deep-checker
surfaces: [outbound, jobs]
needs: []
priority: 1
cost: l
cap: 15
depth: quick
---

# logic/partial-failure

## Look for

Work that spans two systems with no way to finish or undo together:
- a database write, then an event, email, payment or call to another service that can fail with no retry or outbox;
- a charge made, then the order write fails;
- a transaction that holds open while calling out;
- retries that repeat the part that already succeeded.

## Real or false

An outbox table, a saga with compensations, or a retry with idempotency on the second step makes it safe; name it.

## Proof

The two steps and what is left behind when the second fails. Money or data out of sync `critical`; a lost notification `medium`.
