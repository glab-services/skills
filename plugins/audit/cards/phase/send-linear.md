---
agent: main
cost: s
---

# phase/send-linear

Send approved tasks to Linear through the user's Linear connector. Run in the session that has the connector, not a subagent: a subagent limited to `Read, Bash` cannot reach connector tools.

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

- `destination:` is `linear:<team key>`. Without a Linear connector in the session, every task is `failed` with `no Linear connector`.
- Search the team's issues for the text `audit-fp: <fp>`.
- Task: create an issue in the team with the title and body, label `audit` when the team has it.
- Security task: only into a private team the user named in `security-destination:`; otherwise `kept`.
