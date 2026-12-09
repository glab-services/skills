---
name: weight
description: How to weigh a project issue or request in points — areas, done-when items, contract, unknown cause, Sensitive — and what the weight decides — small, medium, or split. Preloaded by project:planner; the lead and the manager load it when they weigh.
---

# Weight

Count what the issue text says, not a guess of lines.

| Signal | Points |
|---|---|
| each area it touches: a service, package or top-level folder | +1 |
| each *Done when* item | +1 |
| it changes a contract others rely on: an API, CLI, file or wire format, a public function | +1 |
| its cause or approach is unknown and needs finding first | +1 |
| Sensitive: stored data, a schema, authorization, secrets or money | +2 |

| Weight | Size | Path (`project:manager` *Size the request*) |
|---|---|---|
| 1–2 | small | Direct or Light |
| 3–5 | medium | Planned |
| 6 or more | too big | split before anyone builds it |

Between two values, take the higher one.

Write it as one line, `Weight: <n> — areas <a>, done-when <d>, contract <c>, unknown <u>, sensitive <s>`.

**Split** so that each part weighs 5 or less, has its own *Done when*, and together the parts cover the whole. A part another part needs, such as a migration or a shared package, comes first, and the parts that use it say `Depends on:` it.

## Examples

- `docs: fix the install steps` — one area, one *Done when*: `Weight: 2 — areas 1, done-when 1, contract 0, unknown 0, sensitive 0`. Small.
- `Add a payment status endpoint and show it in the web app` — areas api and web, three *Done when* items, a new API, money: `Weight: 8 — areas 2, done-when 3, contract 1, unknown 0, sensitive 2`. Split into `api: payment status endpoint` (Sensitive, weight 5) and `web: show payment status`, which says `Depends on:` the first.
