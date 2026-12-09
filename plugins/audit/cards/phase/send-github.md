---
agent: sender
cost: s
---

# phase/send-github

Send approved tasks to a GitHub repo with `gh`.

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

- `destination:` is `github:<owner>/<repo>`.
- Search: `gh issue list --repo <owner>/<repo> --state all --search '"audit-fp: <fp>"' --json url`.
- Task: `gh issue create --repo <owner>/<repo> --title <title> --body-file <file> --label audit` (create the `audit` label first if `gh label list` lacks it; drop the label if you may not).
- Security task: a draft repository security advisory, `gh api -X POST repos/<owner>/<repo>/security-advisories` with `summary`, `description` and `vulnerabilities: []`. Without the permission it is `kept`, not an issue.
