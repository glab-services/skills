---
agent: synthesizer
cost: m
---

# phase/root-causes

Group findings under the one change that removes them all.

## Inputs

`run:`: read `merged.jsonl` (skip `status: rejected`), `notes.jsonl`, `maps/`. Output `synthesis/root-causes.md`.

## Steps

1. Look for one cause behind several findings: the same missing middleware, the same unsafe helper used in many places, a pattern copied across services, a missing constraint behind several data bugs, a missing shared client setting behind several timeouts.
2. A group needs a cause you can name from the findings' `file`, `key`, `detail` and `fix` and the maps (a file, a function, a missing layer), and one fix that removes every finding in it. Similar titles alone are not a cause. You do not open audited code.
3. A finding belongs to at most one group. Leave the rest out: they stand alone.

## Output

```
## <cause, one line>
Fix: <the one change>
Where: <file or layer>
Findings: <n>, worst <severity>
FPs: <fp> <fp> …
```

Groups ordered by worst severity, then by size. Use only fps from `merged.jsonl`; never invent one.
