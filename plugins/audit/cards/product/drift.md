---
agent: checker
surfaces: [always]
needs: [epics]
priority: 2
cost: m
cap: 15
depth: standard
---

# product/drift

## Look for

Behaviour in the code that no epic asks for, from the maps' entry points and features:
- endpoints, jobs, screens or roles no epic mentions;
- anything in a `"kind":"out"` row of `epics.jsonl` that was built anyway.

## Real or false

Plumbing (health checks, admin tooling the team clearly needs, migrations) is not drift. Drift is product behaviour a user or customer would see or rely on.

## Proof

The entry point and the epic that excludes it, or the search across epics that found no mention. Out-of-scope work built: `medium`; unrequested behaviour: `low`, `medium` when it touches money, data or permissions.
