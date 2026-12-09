# `project` — reference

The raw facts of the `project` plugin: every skill, agent and workflow, what each takes and what each leaves behind. How to install and use it is in `plugins/project/README.md`.

## Entry points

| You type | Session | Does |
|---|---|---|
| (nothing; loads at session start) | any code session | `project:manager` runs the session's work |
| `/project:lead ["<milestone>"]` | the lead | agree the scope, write the issues, review and merge |
| `/project:lead status "<milestone>"` | the lead | count issues by label, answer questions, close split parents |
| `/project:lead review "<milestone>"` | the lead | review and merge each PR into stage |
| `/project:lead final "<milestone>"` | the lead | e2e and regression tests on stage, then the stage → `main` PR |
| `/project:next "<milestone>"` | a manager, one per repo | take the next issue and build it, a batch per session |
| `/project:issue <owner>/<repo>#<n>` | a manager | take one issue, or continue it from its handoff |
| `/project:plan [task]` | a manager | write a short plan yourself (Light tasks) |
| `/project:commit [paths]` | a manager | commit through `project:committer` |
| `/project:push [remote]` | a manager | push, showing what goes where |
| `/project:docs [#<n> …] [<branch>]` | a manager, or by hand | write the docs of finished work |

## Skills

| Skill | Invoked by | Arguments | Does | Reads | Writes |
|---|---|---|---|---|---|
| `manager` | loaded at session start | — | the operating model: size the request, run the pipeline, gate, handoff, talk, decide | `AGENTS.md` (`Gate line:`), `CLAUDE.md` | the handoff comment on the task's issue |
| `lead` | `/project:lead` | `[status \| review \| final] ["<milestone>"]` | scope → issues in a milestone; review and merge PRs into stage; final tests | `AGENTS.md` (stage branch, `product-wiki:`), the product wiki | milestone, issues, labels, merges into stage, the epic's `Milestone:` line |
| `next` | `/project:next` | `"<milestone>"` | pick, build, PR into stage; one open PR; batches of ≤ 5 issues or ≤ 10 points | the milestone's issues | branches, PRs into stage, labels, handoffs, split issues |
| `issue` | `/project:issue`, the manager | `<owner>/<repo>#<n>` | read an issue into `plan/issue-<n>/issue.md`; print `HANDOFF` when one exists | the issue and its comments | `plan/issue-<n>/issue.md` |
| `plan` | preloaded by `project:planner`; `/project:plan` | `[what to build or fix]` | open or use the task's issue, then write `plan/<slug>/plan.md` | the code | the issue, `plan/<slug>/plan.md` |
| `weight` | preloaded by `project:planner`; loaded by lead and manager | — | weigh a task in points; small, medium or split | the issue or request | the `Weight:` line |
| `commit` | `/project:commit`, the pipeline | `[paths]` | dispatch `project:committer` | `git status` | commits |
| `push` | `/project:push`, the pipeline | `[remote]` | show the commits going out; push own or stage branch at once, `main` only on the user's word | — | the push |
| `docs` | `/project:docs`; `/project:next`'s last issue; the manager | `[#<n> …] [<branch>]` | per changed folder `STRUCTURE.md` and `README.md`, then the specs and feature pages, current state only | merged PRs or the branch's commits | docs files (committed separately) |
| `security` | preloaded by every agent | — | evidence and safety rules; the durability list for data, format and concurrency paths | — | — |
| `comments` | preloaded by `project:developer` | — | minimal comments; never drop a TODO or FIXME silently | — | — |

`docs` runs forked (`context: fork`) on sonnet.

## Agents

| Agent | Model | Tools | Preloads | Used in | Does |
|---|---|---|---|---|---|
| `planner` | opus | Read, Write, Grep, Glob, Bash | `plan`, `weight`, `security` | pipeline step 1 | opens the issue, writes `plan/<slug>/plan.md`, or reports `SPLIT: <n> parts`; never code |
| `developer` | sonnet | Read, Write, Edit, Grep, Glob, Bash | `security`, `comments` | step 2 and fix rounds | builds the plan, runs the gate line once, writes `plan/<slug>/result.md`; never commits |
| `reviewer` | sonnet | Read, Grep, Glob, Bash | `security` | step 3 | one pass over diff, plan, `AGENTS.md` and correctness; ends `SHIP` or `FIX`; with `blind`, the target only |
| `committer` | haiku | Read, Grep, Glob, Bash | `security` | step 4 | Conventional Commits, explicit paths, splits unrelated work; never pushes |

## The output style

`plain` (`plugins/project/output-styles/plain.md`): answer first, plain words, connected sentences, prose by default. Turn on with `/config` → Output style, or `"outputStyle": "project:plain"`. It changes only how the session talks.

## Workflow: one task (`project:manager`)

1. **Size** with `project:weight`: Answer (no agent), Direct (weight 1–2, ~20 lines, no behaviour change), Light (1–2, otherwise), Planned (3–5), Split (6+). Sensitive (stored data, schema, formats, auth, secrets, money) is never Direct or Light.
2. **Plan:** `project:planner` (Light: `/project:plan` by the manager). Sensitive: the user approves the plan.
3. **Develop:** `project:developer` on branch `<type>/<n>-<short>` from stage, else `main`.
4. **Review:** `project:reviewer`; Sensitive adds a blind reviewer. `FIX` → one fix round → still `FIX` → the user decides.
5. **Commit:** `/project:commit`, `Refs #<n>`.
6. **Docs:** `/project:docs` and its own commit (in a batch, the last issue only).
7. **Gate:** the manager runs the gate line once on the final tree.
8. **Push:** `/project:push`.

Each stage is announced as `<slug> · <stage> · <verdict>`; each dispatch is named `<agent>: <area>: <what>`.

## Workflow: a milestone (`/project:lead` with `/project:next`)

1. Lead: agree the scope (or read a `ready` epic), one milestone, issues titled `<area>: <what>` with `Weight:`, `## Goal`, `## Done when`, `Depends on:`; labels `type/…`, `area/…`, `status/ready`.
2. One manager per repo: `/project:next "<milestone>"`. It resumes its own sent-back or unfinished issue first, else takes the first ready issue whose dependencies are closed, its last area first.
3. Manager builds it through the pipeline, opens a PR into stage (`Closes #<n>`), labels `status/review`, and waits: one open PR at a time.
4. Lead reviews (CI green, diff matches *Done when*, no conflict) and squash-merges into stage, closes the issue; or sends it back with `Changes needed` and `status/changes`.
5. Batch: at most 5 issues or 10 points per manager session; its last issue writes the docs for all `docs/pending` issues in a `Docs for #…` PR; then a fresh session.
6. Lead `final`: no `docs/pending` left, then `/test:e2e` and `/test:regression origin/main`; failures become `type/fix` issues; green → offer the stage → `main` PR, merged on the user's word.

## Labels

`status/ready`, `status/doing`, `status/question`, `status/review`, `status/changes`, `status/split`, `docs/pending`, `type/<type>`, `area/<area>`.

## Files and lines

| Where | What |
|---|---|
| `AGENTS.md` `Gate line:` | the repo's gate, one shell line |
| `AGENTS.md` stage branch | the stage branch name; default `stage` |
| `AGENTS.md` `product-wiki:` | the product wiki `<owner>/<repo>` |
| `plan/<slug>/` | `issue.md`, `plan.md`, `result.md`, `handoff.md`; never committed |
| issue comment `<!-- project:handoff -->` | the task's state, edited in place |
