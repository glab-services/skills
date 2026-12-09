---
agent: deep-checker
surfaces: [db, migrations, schema]
needs: []
priority: 1
cost: l
cap: 15
depth: quick
---

# logic/data-integrity

## Look for

Data that can be lost or silently changed:
- migrations that cannot roll back, drop columns still read by the running version, or lock big tables;
- a stored or wire format changed with no window where old and new readers both work;
- IDs, keys, paths or names trimmed, case-folded or re-encoded on the way in;
- a decode applied twice, or two places that encode the same value;
- automatic "repair" code that overwrites on a guess;
- missing foreign keys or unique constraints the code relies on.

## Real or false

Compare the migration with the code of the previous release when the repo has tags. Any change to a write path, checksum or retry is top severity until shown otherwise.

## Proof

The migration or code path, and the data that is lost or changed. Loss or corruption `critical`.
