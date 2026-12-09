---
agent: sender
cost: s
---

# phase/send-gitlab

Send approved tasks to a GitLab project with `glab`.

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

- `destination:` is `gitlab:<group/project>` (and the host, for self-managed GitLab, as `glab` is configured).
- Search: `glab issue list -R <project> --all --search "audit-fp: <fp>"`.
- Task: `glab issue create -R <project> --title <title> --description "$(cat <file>)" --label audit`.
- Security task: the same with `--confidential`. If the issue does not come back confidential, it is `failed` and you close it at once with `glab issue close`.
