---
agent: synthesizer
cost: m
---

# phase/chains

Find findings that are worse together than alone.

## Inputs

`run:`: `merged.jsonl` (skip `status: rejected`), `maps/`. Output `synthesis/chains.md`.

## Steps

A chain is two or more findings where one gives an attacker or a failure what the next needs. Examples: SSRF plus readable cloud metadata; an id that can be enumerated plus a missing owner check; an unsigned webhook plus no idempotency on the money it moves; a swallowed error plus no alert on the same path; a contract mismatch plus a consumer that writes what it misread.

For each chain, check from the findings' `file`, `key` and `detail` and the maps that every step reaches the next: the same entry point, data or service. You do not open audited code; a link you cannot show from these is not a chain. Rate the chain on the `audit:finding` scale by what the whole chain achieves.

## Output

```
## <what the chain achieves>
Severity: <level>  Evidence: proven|inferred (proven only if every step is)
Steps: <fp> → <fp> → …
Path: <two or three sentences>
Break it at: <the single fix that cuts the chain cheapest>
```

No chains is a valid result: write `No chains found.` and what you looked for.
