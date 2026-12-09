---
agent: scanner
surfaces: [always]
needs: [epics]
priority: 3
cost: s
cap: 15
depth: standard
---

# product/conflicts

## Look for

Epic pages that contradict each other: two rules for the same thing (refunds, limits, who may do what, retention), one epic's *In scope* in another's *Out of scope*, two *Done when* lines no build can meet together. Read the wiki pages your dispatch names; no code.

## Real or false

Different wording of the same rule is not a conflict. A conflict is two statements that cannot both be true of one build.

## Proof

Quote both lines, each with its page. `file` is the page, `key` the rule's subject. Severity `medium`, `high` when money or permissions are involved.
