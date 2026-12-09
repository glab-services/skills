---
agent: checker
surfaces: [db, infra]
needs: []
priority: 3
cost: m
cap: 15
depth: standard
---

# reliability/backups

## Look for

From infra code, CI and runbooks in the repos: are the data stores backed up, how often, where, encrypted, and has a restore ever been tested; point-in-time recovery for the main database; backups of object storage and secrets.

## Real or false

Absence in the repo is not proof of absence: write what you could not see as `UNVERIFIED` in your report, and a finding only for what the repo shows wrong or missing on purpose.

## Proof

The config or the gap. No backup of the main store `critical`; never tested restore `high`.
