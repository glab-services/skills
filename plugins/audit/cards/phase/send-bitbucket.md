---
agent: sender
cost: s
---

# phase/send-bitbucket

Send approved tasks to a Bitbucket Cloud repo's issue tracker.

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

- `destination:` is `bitbucket:<workspace>/<repo>`. The repo's issue tracker must be on.
- Auth: `curl --netrc` with the user's own `~/.netrc` entry for `api.bitbucket.org`. Never read, print or copy that file. Without an entry, every task is `failed` with `no Bitbucket login`.
- Search: `GET https://api.bitbucket.org/2.0/repositories/<workspace>/<repo>/issues` with `q=content.raw ~ "audit-fp: <fp>"`.
- Task: `POST` the same path with `{"title": …, "content": {"raw": …}, "kind": "bug"}` built by `jq`.
- Security task: always `kept`. Bitbucket issues have no confidential flag; it stays in the report.
