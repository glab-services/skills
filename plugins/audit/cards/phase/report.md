---
agent: reporter
cost: m
---

# phase/report

Write the run's report and the list of tasks that could be sent.

## Inputs

`run:`: `run.md`, `merged.jsonl`, `notes.jsonl`, `coverage.md`, `diff.md` when there is a previous run, `synthesis/*.md`, `ledger.tsv`. Outputs `report.md` and `tasks.jsonl`.

## report.md

1. **Summary:** five lines at most: what was audited, the findings and the places they are in (`merge`'s `places`: one place is one repo, file and key, which several cards can report), the counts by severity and how many verified, the top three risks in plain words.
2. **Scope:** repos with the pinned `sha`, depth, cards run and skipped, budget used (from `audit.sh ledger <run> sum`).
3. **Risk map**, **Top fixes**, **Chains**: from the synthesis files, shortened, never reworded into new claims.
4. **Findings:** every `critical` and `high` in full (title, place, detail, fix, evidence, status, fp), the findings of one `group` together, the most severe first; `medium` and `low` as a table. Findings from `security/*` cards go in their own section, `## Security findings`, so the report can be shared without it.
5. **Not checked:** from `coverage.md`. Never write or imply that something unchecked is safe.
6. **Since last run:** from `diff.md`, when present.
7. **Method:** cards, verification, what `UNVERIFIED` lines said.

No secret values anywhere; no URL with credentials.

## tasks.jsonl

One row per top fix, then one per `critical` or `high` finding that no top fix removes:

```json
{"id":"t1","title":"<area>: <what>","body":"<markdown: what, where, fix, Done when, Weight line, then one `audit-fp: <fp>` line per finding>","severity":"<worst>","security":true,"fps":["…"]}
```

`security` is true when any finding in it comes from a `security/*` card or is a chain that ends in one. Write each row with `jq -nc`.
