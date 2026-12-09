---
agent: deep-checker
surfaces: [db, concurrency]
needs: []
priority: 1
cost: l
cap: 15
depth: quick
---

# logic/races

## Look for

Check-then-act on shared state with no lock, transaction or atomic update between the check and the act:
- balance, stock, quota or limit checked, then decremented in a second query;
- unique things created after a "does it exist" read, with no unique constraint;
- read-modify-write of a counter or a JSON field;
- caches updated after the store, in the wrong order.

## Real or false

Never wave a race away as unlikely: at production rates a small window happens. Dismiss it only by naming the lock, the transaction isolation, the atomic statement or the constraint that prevents it.

## Proof

The two steps and the interleaving that breaks them (two requests both pass the check). Double spend or overdraw `critical`; duplicates `high`.
