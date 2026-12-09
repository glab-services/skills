---
agent: runner
surfaces: [always]
needs: []
priority: 1
cost: m
cap: 15
depth: quick
---

# tests/test-run

## Look for

Run the repo's own test suite as a baseline, with its own command (`AGENTS.md`, `Makefile`, `package.json` scripts, CI files). Never add a framework or install global tools. Start local services only when your dispatch says `services: yes`.

## Real or false

A failure is a finding only when it shows a product bug; a broken test setup is a `skipped` line in your report, with the reason.

## Proof

The command, counts (passed, failed, skipped) in your report, and each failing test as a finding: `file:line`, test name, the assertion. A red main-flow test `high`.
