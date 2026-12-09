---
agent: checker
surfaces: [frontend]
needs: []
priority: 3
cost: m
cap: 15
depth: standard
---

# perf/frontend

## Look for

Web or mobile front ends: large bundles (whole libraries imported for one function), no code splitting, images not sized or compressed, the same data fetched on every render, lists rendered without virtualization, blocking scripts in the head.

## Real or false

Measure when the repo can build: the bundle report or build output beats a guess; say which you used.

## Proof

The import or component and the size or request count. On the first page `high`.
