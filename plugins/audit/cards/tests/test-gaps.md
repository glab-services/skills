---
agent: checker
surfaces: [always]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# tests/test-gaps

## Look for

The critical paths from the map (auth, money, data writes, the main user flows): which have no test at all, or only tests that mock the part that matters.

## Real or false

Count a path as tested only when a test calls it and asserts its result; a test that only checks it does not throw is weak.

## Proof

The path and where its test should be. Money or auth untested `high`; others `medium`.
