---
agent: checker
surfaces: [always]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# logic/edges

## Look for

Edge inputs on the main flows: empty lists and strings, zero and negative numbers, the maximum (page size, file size, amount), pagination off by one or unstable without an order, duplicates submitted twice, unicode and very long input, missing optional fields.

## Real or false

Validation at the boundary (schema, DTO) counts when it covers the case; check it is applied on every entry point.

## Proof

The input and the wrong result. A crash or wrong total in a main flow `high`.
