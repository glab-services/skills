---
agent: checker
surfaces: [db]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# perf/queries

## Look for

Database access in request paths: N+1 queries (a query per item in a loop, lazy loading in serializers); queries with no `LIMIT` on tables that grow; `SELECT *` of wide rows to use one field; counts done by loading rows; the same query repeated in one request.

## Real or false

A loop over a list that is bounded small by design is not N+1; name the bound.

## Proof

The loop or call and the number of queries it makes for n items. In a main list or search `high`.
