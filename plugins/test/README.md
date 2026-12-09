# test

Manual QA for Claude Code: three commands you type in any session — `/test:unit`, `/test:e2e` and `/test:regression`. Each runs in its own tester agent (sonnet), so the test output stays out of your session, and you get back a verdict of at most 15 lines. It uses the repo's own test commands and never adds a framework. It works on its own, or beside `project`, whose lead runs the e2e and regression checks before a release.

Every skill, agent and verdict, in full: [`docs/features/test.md`](../../docs/features/test.md).

## Requirements

- Claude Code (CLI or desktop app), on Linux with bash.
- The repo's own test toolchain, and for `/test:e2e` whatever starts its local dependencies (Docker compose, a `make` target, a script).
- `git`, for `/test:regression`, with `origin/main` (or the base you name) fetched.

## Install

1. Add the marketplace once per machine. It is public, so no access is needed:
   ```bash
   claude plugin marketplace add glab-services/skills
   ```
2. Install the plugin, in the code repo:
   ```bash
   claude plugin install test@glab-services
   ```
3. Later: `claude plugin update test@glab-services`.

To try it without installing: `claude --plugin-dir ./plugins/test`.

**Temp files.** The tester writes temp files and logs under `$TMPDIR`. On a host where `/tmp` is small or shared, set `TMPDIR` to a roomy folder, or write it in `~/.claude/host.md`, a short Markdown note of facts about your machine that the tester reads, for example: `Temp files go in /data/tmp/claude, never /tmp.`

## Set up

Nothing to set up. The tester finds the test commands in `AGENTS.md` first, then `Makefile`, `package.json`, `go.mod`, `pyproject.toml`, `Cargo.toml` or CI files. Naming them in `AGENTS.md` makes it faster and exact.

## Use it

### `/test:unit`

```
/test:unit                              # tests of the files you changed since origin/main
/test:unit src/billing/invoice.ts       # write the missing tests for a file, then run them
/test:unit "rounding of 0.1 + 0.2 in totals"   # write a failing test that reproduces a bug
```

New tests cover the normal case, the edges (empty, zero, limit) and the errors, through the public interface, in the repo's style. A reproduction is left failing, on purpose.

### `/test:e2e`

```
/test:e2e                 # start local dependencies, run the whole e2e or integration suite, stop them
/test:e2e checkout        # only the checkout flow
/test:e2e #128            # write an e2e test that walks issue 128's steps
```

Only local services: it never calls a live or production endpoint. Without an e2e suite it answers `BLOCKED: no e2e suite`.

### `/test:regression`

```
/test:regression                 # full suite here; failures rerun on origin/main
/test:regression release/2.4     # compare with another base
```

A failure that passes on the base is `NEW`, a regression; one that fails on both is `OLD`.

### Verdicts

`PASS`, `FAIL`, `REPRODUCED`, `NOT REPRODUCED`, `REGRESSED: <n> new`, `OLD FAILURES ONLY`, or `BLOCKED: <why>`, with the command, the counts, each failure as `file:line — test — cause`, and the log path.

## What it never does

- Edit anything but test files: a bug in the code is reported, not fixed.
- Commit, push, or delete what it did not create.
- Use real credentials, or leave a server or watcher running.

## When something goes wrong

- **`BLOCKED: no e2e suite`:** the repo has no e2e or integration target the tester can find; name it in `AGENTS.md`.
- **`BLOCKED` on dependencies:** the local services did not become healthy; the log path is in the report.
- **A full `/tmp`:** set `TMPDIR`, as above.
