---
agent: checker
surfaces: [schema]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# perf/indexes

## Look for

Compare the queries the code makes with the schema and migrations: filters, joins and sorts on columns with no index; leading wildcards; functions on indexed columns; indexes that duplicate others.

## Real or false

Small tables do not need indexes; say when the map or schema shows a table is small by design.

## Proof

The query, the column and the missing index, with the migration that should add it. On a growing table in a main path `high`.
