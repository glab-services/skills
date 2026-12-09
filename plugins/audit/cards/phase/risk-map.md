---
agent: synthesizer
cost: s
---

# phase/risk-map

Rate risk per epic and per area by fixed rules, so two runs rate the same facts the same way.

## Inputs

`run:`: `merged.jsonl`, `coverage.md`, `maps/`, `epics.jsonl` when present, `synthesis/chains.md`. Output `synthesis/risk-map.md`.

## Rules

Count findings that are not `rejected`. A cell is:
- **red:** any `critical`, or a `high` that is `verified`, or a chain rated `critical` touching it;
- **amber:** any other `high`, or 3 or more `medium`;
- **green:** none of the above, and every card that applies to it ran;
- **grey:** none of the above, and a card that applies was skipped, blocked or not run. Grey is not green: say which cards.

## Output

1. `## By area`: `| repo | area | rating | critical | high | medium | low | verified | not checked |`. A finding's area is its `area` field, else the map's area holding its `file`.
2. `## By epic` (only with epics): `| epic | rating | findings | not built | notes |`, from the findings' `epic` field and the `product/coverage` findings.
3. `## Not checked`: each grey cell's missing cards, from `coverage.md`.

Numbers only from the files. No adjectives the rules do not give.
