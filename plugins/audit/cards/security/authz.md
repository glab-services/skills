---
agent: deep-checker
surfaces: [auth]
needs: []
priority: 1
cost: l
cap: 15
depth: quick
---

# security/authz

## Look for

Authorization on every entry point the map lists (routes, RPC, GraphQL resolvers, jobs fed by users, admin pages):
- object level: a record loaded by an id from the request, with no owner or tenant check (IDOR);
- function level: a privileged action with no role check;
- tenant isolation: queries without the tenant filter;
- mass assignment: a request body written straight to a model, including role or owner fields;
- rules copied from a neighbouring route rather than the spec, which fail toward the permissive one.

## Real or false

Find the check before calling it missing: middleware, decorators, policy classes, row-level security in the database. A check after the data is already returned or written is missing.

## Proof

The entry point, the load or write without the check, and the request that exploits it (as user B, ask for user A's id). `phase/reproduce` can turn that into a test. Another user's data or money `critical`; a privileged action `high`.
