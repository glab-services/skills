---
agent: sender
cost: s
---

# phase/send-file

Write approved tasks to one Markdown file and one CSV.

## Inputs

`run:`, `tasks:` (`<run>/tasks.jsonl`), `ids:` (the task ids the user approved), `destination:` (from the setup line), `security-destination:` (where security tasks go, or `report`).

## Always

- Send only the ids in `ids:`. Each body already ends with its `audit-fp:` lines.
- Before each task, search the destination for its first `audit-fp:` line; when found, record it as `exists` and skip.
- A task with `"security": true` goes only where this card says. When that fails, it stays in the report: never fall back to a public place.
- Append one line per task to `<run>/sent.jsonl` with `jq -nc`: `{"id","dest","result":"sent|exists|failed|kept","url":"<link or path or empty>","why":"<for failed or kept>"}`.
- Use only the user's existing login. Never print a token.

## Report

`sent <n>  exists <e>  kept <k>  failed <f>`, and each failure's reason.

## How

- `destination:` is `file:<folder>`. Write `<folder>/audit-<run name>.md` and `<folder>/audit-<run name>.csv`. Refuse a folder inside an audited clone.
- Search: `grep -rl "audit-fp: <fp>" <folder>` over earlier files.
- Markdown: one `## <title>` section per task with its body. CSV: `id,title,severity,security,fps`, written with `jq -r '@csv'`.
- Security task: written only when `security-destination:` is `file`; otherwise `kept`.
