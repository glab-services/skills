---
agent: deep-checker
surfaces: [always]
needs: []
priority: 1
cost: l
cap: 15
depth: quick
---

# logic/state

## Look for

Every entity with a status (orders, payments, subscriptions, tickets, jobs): write down its states and the transitions the code allows. Look for:
- transitions that should not exist (cancelled → paid, refunded → shipped);
- steps that can be skipped by calling a later endpoint directly;
- status set in more than one place with different rules;
- terminal states that can still change.

## Real or false

Find where transitions are guarded: a state machine library, a `WHERE status = ...` in the update, a check before the write. A guard only in the UI is none.

## Proof

The entity, the bad transition, the call that makes it. Money or access granted by a bad transition `critical`; otherwise `high`.
