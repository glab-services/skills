# `test` — reference

The raw facts of the `test` plugin. How to install and use it is in `plugins/test/README.md`.

## Entry points

| You type | Session | Does |
|---|---|---|
| `/test:unit [path \| symbol \| bug description]` | any | run or write unit tests |
| `/test:e2e [flow \| #issue \| issue description]` | any | run the e2e or integration suite, one flow, or reproduce an issue |
| `/test:regression [base ref]` | any | find new failures against a base, default `origin/main` |

`/project:lead final` runs `/test:e2e` and `/test:regression origin/main`.

## Skills

Each runs forked (`context: fork`) in a `test:tester` agent, in the foreground (`background: false`), so test output stays out of the session.

| Skill | No argument | With an argument | Verdicts |
|---|---|---|---|
| `unit` | runs the unit tests of the files changed since the merge base with `origin/main`, plus the working tree; the whole unit suite if the runner cannot narrow | a path or symbol: lists normal, edge and error cases, writes the missing tests through the public interface and runs them; a bug description: writes the smallest failing reproduction and leaves it failing | `PASS`, `FAIL`, `REPRODUCED`, `NOT REPRODUCED`, `BLOCKED: <why>` |
| `e2e` | finds the suite and how the repo starts its dependencies (compose, `make`, scripts), starts them locally, waits for health, runs the whole suite, stops what it started | a flow: only its tests; `#<n>` or a description: writes one e2e test that walks the issue's steps | same; `BLOCKED: no e2e suite` without one |
| `regression` | runs the full suite here (unit, plus integration or e2e when its dependencies start locally); reruns only the failures on `origin/main` in a temporary worktree under `$TMPDIR`; classifies each as `NEW` or `OLD` | a base ref instead of `origin/main` | `PASS`, `REGRESSED: <n> new`, `OLD FAILURES ONLY`, `BLOCKED: <why>` |

## Agents

| Agent | Model | Tools | Preloads | Used by | Does |
|---|---|---|---|---|---|
| `tester` | sonnet | Read, Write, Edit, Grep, Glob, Bash | — | all three skills | finds the repo's own test commands, runs and writes tests, edits test files only, never commits or pushes |

**The tester's rules:** the repo's own commands (`AGENTS.md`, `Makefile`, `package.json`, `go.mod`, `pyproject.toml`, `Cargo.toml`, CI), never a new framework; local services only, no real credentials; stops only what it started, by PID or its own name; temp files and logs under `$TMPDIR`; a result not seen run is `UNVERIFIED`.

**Its report:** at most 15 lines: the verdict, the command, counts (passed, failed, skipped), each failure as `file:line — test — cause`, the tests it added, the log path.
