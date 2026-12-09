---
agent: checker
surfaces: [always]
needs: []
priority: 2
cost: s
cap: 15
depth: standard
---

# logic/errors

## Look for

Errors swallowed (`catch {}`, `except: pass`, ignored return values); failures reported to the user as success; defaults that hide a missing record (`?? 0`, `or []` on a lookup that must exist); retries that hide a permanent failure; errors logged and then the work continues as if it succeeded.

## Real or false

An ignored error is fine when the code that follows does not depend on the result; say why.

## Proof

The call, the ignored error and what goes wrong after it. A lost write reported as saved `high`.
