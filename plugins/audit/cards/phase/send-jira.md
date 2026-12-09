---
agent: main
cost: s
---

# phase/send-jira

Send approved tasks to Jira through the user's Jira connector. Run in the session that has the connector, not a subagent: a subagent limited to `Read, Bash` cannot reach connector tools.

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

- `destination:` is `jira:<project key>`. Without a Jira connector in the session, every task is `failed` with `no Jira connector`.
- Search with the connector's JQL search: `project = <key> AND text ~ "\"audit-fp: <fp>\""`.
- Task: create an issue of type Task (Bug when the worst severity is `critical` or `high`), the title as summary, the body as description, label `audit`.
- Security task: only when the project has an issue security level the connector can set; otherwise `kept`.
