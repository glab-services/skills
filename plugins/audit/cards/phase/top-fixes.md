---
agent: synthesizer
cost: m
---

# phase/top-fixes

Pick the 10 fixes worth doing first, each ready to be an issue.

## Inputs

`run:`: `synthesis/root-causes.md`, `synthesis/chains.md`, `synthesis/risk-map.md`, `merged.jsonl` (not `rejected`). Output `synthesis/top-fixes.md`.

## Steps

1. Candidates: each root-cause group, each chain's *Break it at* fix, and each `critical` or `high` finding in no group.
2. Order by: the worst severity removed; then verified before inferred; then the number of findings removed; then the lower weight.
3. Weigh each with the project plugin's rule, so `/project:lead` can take it as is: +1 per area touched, +1 per *Done when* item, +1 if it changes a contract, +1 if the approach is unknown, +2 if Sensitive (stored data, a schema, authorization, secrets or money). A fix over 5 is split into parts of 5 or less, each with its own *Done when*.

## Output

Ten entries at most:

```
## <n>. <area>: <what to change>
Removes: <fps>  Worst: <severity>  Evidence: <verified/proven counts>
Why first: <one sentence>
Done when:
- <a result someone can check>
Weight: <n> — areas <a>, done-when <d>, contract <c>, unknown <u>, sensitive <s>
```
