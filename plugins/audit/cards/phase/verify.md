---
agent: verifier
cost: m
---

# phase/verify

Try to disprove one finding. A finding survives only when you cannot.

## Inputs

`finding:` (one line of `merged.jsonl`, with its `fp`), `clone:`, `map:`, `run:`, `audit.sh:`, `proofs:` (`<run>/proofs/<fp>/`).

## Steps

1. Restate the claim in one sentence: what input, through which path, causes what.
2. List what would make it false: a check upstream (middleware, gateway, framework default), a constraint in the store, a caller that never passes that input, a config that turns it off, dead code that no entry point reaches.
3. Check each in the code at the pinned commit. Read the callers and the config, not only the file named.
4. You may run read-only commands in the clone: grep, the type checker, a single existing test. Never edit it. To show the bug, write one short script in `proofs:`, and nowhere else, that loads the clone's code by path and prints the wrong result; local only, no network.
5. Decide:
   - **verified:** the path holds and nothing you found stops it;
   - **rejected:** you can point at the file and line that stops it.
   When you cannot decide, it is `verified` with `inferred` evidence: the reader decides, not you.
6. Record it, once:
   `bash <audit.sh> verdict <run> <fp> verified|rejected proven|inferred <proof|-> "<reason in one sentence>"`
   `proven` only when a command you ran showed it; `proof` is that command, with the script's path in `proofs:`, so a reader can run it again.

## Report

`verdict: <fp> verified|rejected`, the reason, and whether `phase/reproduce` could prove it (yes, with the test it would write, or no, and why).
