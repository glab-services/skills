---
agent: checker
surfaces: [always]
needs: [epics]
priority: 1
cost: m
cap: 15
depth: standard
---

# product/coverage

## Look for

Each row of `epics.jsonl` with `"kind":"done"` is one *Done when* line of one epic. For each, find the code that does it and the test that checks it, using the maps of every repo.
- not built at all;
- built halfway: the happy path only, one role of several, no error path;
- built but untested.

## Real or false

A line is covered when a person could check it against running code. A feature flag that is off, a stub, or a TODO counts as not built. Name the closest code you found, so a reader can judge.

## Proof

The file and function that should do it, or the search you ran that found nothing. `epic` is set on every finding. Severity: not built `high`, halfway `medium`, untested `low`.
