---
agent: fetcher
cost: s
---

# phase/fetch

Clone or update one repo and pin the commit the audit reads.

## Inputs

`source:` (a clone URL from any git host), `repo:` (its short name), `ref:` (a branch, tag or commit, or `-` for the default branch), `clone:` (the folder to clone into), `output:`.

## Steps

1. Use only the logins the user already has: an SSH key, a git credential helper, `gh`/`glab` auth. Set `GIT_TERMINAL_PROMPT=0` so git never waits for a password. Never put a token in a URL, never print a credential, never read a credential file.
2. If `clone:` holds a git repo with the same remote, `git -C <clone> fetch --tags origin`; otherwise `git clone --filter=blob:none <source> <clone>`.
3. `git -C <clone> checkout --detach <ref>` (for `-`, the remote's default branch: `origin/HEAD`). The working tree is never changed after this.
4. Count the tracked lines of code: `git -C <clone> ls-files -z | xargs -0 cat 2>/dev/null | wc -l` is enough.

## Output

Write `output:` as these lines only, nothing else:

```
repo: <repo>
source: <host>/<path>, never the full URL
ref: <ref>
sha: <full commit>
date: <commit date, ISO>
lines: <n>
```

When the clone fails, write no output; your report's `skipped:` line says `blocked: <git's one-line reason>`, with any credential removed.
