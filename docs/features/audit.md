# `audit` — reference

The raw facts of the `audit` plugin: every skill, agent, card and workflow. How to install and use it is in `plugins/audit/README.md`.

## Entry points

| You type | Session | Does |
|---|---|---|
| `/audit:setup [check]` | the lead's folder, once | asks where it runs, the repos, destinations, depth, services; checks tools and logins; writes the `audit-*:` lines |
| `/audit:lead` | the lead | team and budget, map, estimate, depth, queue, launch, watch, summary, send |
| `/audit:lead status` | the lead | `audit.sh status` and `ledger sum` of the newest run |
| `/audit:lead summary <run>` | the lead | the summary step only, for one run |
| `/audit:manager <run> <name>` | a manager, started by the lead or by you | claim units and run their cards |
| `/audit:check <track/name> [repo]` | any, in the lead's folder | rerun one card on the newest run, verify, show what changed |
| `/audit:report [run]` | any, in the lead's folder | show the send plan, send what you approve |

## Skills

| Skill | Invoked by | Arguments | Does | Writes |
|---|---|---|---|---|
| `setup` | `/audit:setup`; the lead when lines are missing | `[check]` | refuses cloud sessions and native Windows; asks in one message; checks bash ≥ 4.4, `jq`, `git`, the run folder, each repo and destination | the `## Audit` lines in `AGENTS.md`; `/plan/` in `.gitignore` on your word |
| `lead` | `/audit:lead` | `[status \| summary <run>]` | the whole audit, below | `plan/audit/<run>/run.md`, the queue, the ledger, synthesis and report dispatches, sends |
| `manager` | `/audit:manager` | `<run> <name>` | the claim loop, below | findings, verdicts, proofs, status line, ledger points |
| `check` | `/audit:check` | `<track/name> [repo]` | refuses an unknown or phase card and a repo with no map; keeps the old result; reruns; merges; verifies; shows fixed, still, new | `findings-prev/`, `merged-prev.jsonl`, findings |
| `report` | `/audit:report` | `[run]` | rewrites a stale report; shows every task and its destination; sends only the ids you name | `sent.jsonl` |
| `finding` | preloaded by every audit agent | — | the finding format and rules: read-only, no live systems, no secret values, four severities, `proven` or `inferred`, a cap per card | — |

## Agents

All preload `audit:finding`. A card names its agent; the manager or lead dispatches it as `audit:<agent>`.

| Agent | Model | Tools | Runs |
|---|---|---|---|
| `fetcher` | haiku | Bash | `phase/fetch` |
| `mapper` | sonnet | Read, Grep, Glob, Bash | `phase/map` |
| `scanner` | haiku | Read, Grep, Glob, Bash | mechanical cards, `phase/epics` |
| `checker` | sonnet | Read, Grep, Glob, Bash | most check cards |
| `deep-checker` | opus | Read, Grep, Glob, Bash | reasoning-heavy check cards |
| `runner` | sonnet | Read, Grep, Glob, Bash, Write, Edit | `tests/test-run`, `phase/reproduce` (scratch worktree only) |
| `verifier` | opus | Read, Grep, Glob, Bash | `phase/verify`; writes only its proof script |
| `synthesizer` | opus | Read, Grep, Glob, Bash | the four synthesis cards; reads run files, never code |
| `reporter` | sonnet | Read, Grep, Glob, Bash, Write | `phase/report` |
| `sender` | haiku | Read, Bash | `phase/send-github`, `-gitlab`, `-bitbucket`, `-file` |

## Check cards

`plugins/audit/cards/<track>/<name>.md`. Surfaces are what the repo's map must list for the card to run (`always` runs anyway). Priority 1 is dropped last when the budget is short. Points are model tier (haiku 1, sonnet 3, opus 5) × size (`s` 1, `m` 2, `l` 4). Depth is the lowest depth the card runs at.

| Card | Agent | Surfaces | Needs | Priority | Size | Depth |
|---|---|---|---|---|---|---|
| `product/conflicts` | scanner | always | epics | 3 | s | standard |
| `product/contracts` | deep-checker | always | multi-repo | 1 | l | quick |
| `product/coverage` | checker | always | epics | 1 | m | standard |
| `product/drift` | checker | always | epics | 2 | m | standard |
| `product/permissions` | deep-checker | auth | epics | 1 | l | quick |
| `security/abuse` | checker | auth, money | — | 2 | m | standard |
| `security/authn-session` | deep-checker | auth | — | 1 | l | quick |
| `security/authz` | deep-checker | auth | — | 1 | l | quick |
| `security/ci` | checker | ci | — | 2 | m | standard |
| `security/containers` | scanner | containers | — | 3 | s | standard |
| `security/crypto` | checker | always | — | 2 | s | standard |
| `security/deps` | scanner | always | — | 1 | s | quick |
| `security/deserialize` | checker | parsers | — | 2 | m | standard |
| `security/injection` | checker | always | — | 1 | m | standard |
| `security/secrets` | scanner | always | — | 1 | s | quick |
| `security/ssrf` | checker | outbound | — | 1 | m | standard |
| `security/uploads` | checker | uploads | — | 2 | m | standard |
| `security/webhooks` | checker | webhooks | — | 1 | m | standard |
| `logic/data-integrity` | deep-checker | db, migrations, schema | — | 1 | l | quick |
| `logic/edges` | checker | always | — | 2 | m | standard |
| `logic/errors` | checker | always | — | 2 | s | standard |
| `logic/idempotency` | checker | webhooks, jobs, money | — | 1 | m | standard |
| `logic/money` | checker | money | — | 1 | m | standard |
| `logic/partial-failure` | deep-checker | outbound, jobs | — | 1 | l | quick |
| `logic/races` | deep-checker | db, concurrency | — | 1 | l | quick |
| `logic/state` | deep-checker | always | — | 1 | l | quick |
| `logic/time` | checker | time | — | 2 | m | standard |
| `perf/frontend` | checker | frontend | — | 3 | m | standard |
| `perf/hot-path` | checker | service | — | 3 | m | standard |
| `perf/indexes` | checker | schema | — | 2 | m | standard |
| `perf/memory` | checker | always | — | 2 | m | standard |
| `perf/outbound` | checker | outbound | — | 2 | m | standard |
| `perf/queries` | checker | db | — | 2 | m | standard |
| `reliability/backups` | checker | db, infra | — | 3 | m | standard |
| `reliability/health-shutdown` | scanner | service | — | 3 | s | standard |
| `reliability/observability` | checker | service | — | 3 | m | standard |
| `tests/test-gaps` | checker | always | — | 2 | m | standard |
| `tests/test-run` | runner | always | — | 1 | m | quick |

## Phase cards

| Card | Agent | Does |
|---|---|---|
| `phase/chains` | synthesizer | Find findings that are worse together than alone. |
| `phase/epics` | scanner | Turn the product wiki's epic pages into rows the product cards can read. |
| `phase/fetch` | fetcher | Clone or update one repo and pin the commit the audit reads. |
| `phase/map` | mapper | Write the map of one repo. Every check card reads it, so keep it short and true: at most about 150 lines. |
| `phase/report` | reporter | Write the run's report and the list of tasks that could be sent. |
| `phase/reproduce` | runner | Prove one verified finding with a test that fails because of it. |
| `phase/risk-map` | synthesizer | Rate risk per epic and per area by fixed rules, so two runs rate the same facts the same way. |
| `phase/root-causes` | synthesizer | Group findings under the one change that removes them all. |
| `phase/send-bitbucket` | sender | Send approved tasks to a Bitbucket Cloud repo's issue tracker. |
| `phase/send-file` | sender | Write approved tasks to one Markdown file and one CSV. |
| `phase/send-github` | sender | Send approved tasks to a GitHub repo with `gh`. |
| `phase/send-gitlab` | sender | Send approved tasks to a GitLab project with `glab`. |
| `phase/send-jira` | main | Send approved tasks to Jira through the user's Jira connector, in the session that has it. |
| `phase/send-linear` | main | Send approved tasks to Linear through the user's Linear connector, in the session that has it. |
| `phase/top-fixes` | synthesizer | Pick the 10 fixes worth doing first, each ready to be an issue. |
| `phase/verify` | verifier | Try to disprove one finding. A finding survives only when you cannot. |

`main` means the lead's own session, which has your connectors.

## Workflow: an audit (`/audit:lead`)

1. **Setup:** read the `audit-*:` lines; run `/audit:setup` if any is missing.
2. **Team and budget**, asked before every run: managers in parallel, agents per manager, the plan, the cap (percent of the 5-hour or weekly limit, or dollars for the API), the current `/usage` reading. `audit.sh init`, `run.md`, the cap in the ledger.
3. **Map, estimate, depth:** the lead maps every repo itself (`phase/fetch`, `phase/map`), shows `audit.sh estimate` per depth, you pick the depth.
4. **Queue:** a `checks` unit per repo (per area above 40000 lines), a `product` unit when there is a wiki or two repos; each unit's share of points.
5. **Launch:** CLI automatic (background `claude -p` managers, PIDs kept), CLI manual (a line per terminal), or desktop (a session per manager, you approve each).
6. **Watch and guard:** only `status` and `ledger sum`; calibrate with a `/usage` reading after the first unit; at 80 % of the cap no new unit starts; a stale unit is reclaimed only when its manager is gone.
7. **Summary:** `merge`, `diff` with the last run, `coverage`; `root-causes` and `chains`, then `risk-map`, then `top-fixes`, then `report`; the summary and send plan; send only on your word.

## Workflow: a manager (`/audit:manager`)

Loop: `ledger sum` (stop → finish) → `claim` (`CLAIMED`, `WAIT` 60 s, `EMPTY` → finish) → the unit → `release` and points in the ledger.

- `map` unit: `phase/fetch`, then `phase/map`.
- `checks` unit: `audit.sh select`, then each `run` card to its agent, a few at a time, `audit.sh ran` after each; then verify.
- `product` unit: `phase/epics` from the wiki, then the product cards; then verify.
- Verify: `merge`; each open critical and high finding (and medium at `deep`) to `phase/verify`; at `standard` and `deep`, a provable one to `phase/reproduce`; `merge` again.

## `scripts/audit.sh`

| Mode | Does |
|---|---|
| `init` | makes the run folder; refuses one git does not ignore |
| `unit` | writes one queue unit: type, repo, area, deps, share |
| `claim`, `beat`, `release`, `reclaim` | atomic claims, heartbeats (stale after 600 s), blocked after two failures, reclaim only when the owner is gone |
| `status` | one line per unit and manager, then the counts |
| `ledger add`, `ledger sum` | cost, points, `/usage` readings, `cap` (percent) or `capusd`; `stop` at 80 % |
| `select` | the cards a unit runs, and each skipped one with its reason |
| `estimate` | points per repo and depth; plan percent once calibrated |
| `ran`, `verdict` | how a card ended; a verifier's decision |
| `merge` | `merged.jsonl` with fingerprints and places; prints the counts |
| `diff` | new, regressed, still, fixed, unchecked against a previous run |
| `coverage` | checked, skipped, blocked, not run, per unit and card |
| `lint` | every card's frontmatter; the card counts |

## The run folder: `plan/audit/<date>-<n>/`

`run.md`, `queue/`, `status/`, `fetch/`, `repos/` (the clones), `maps/`, `epics.jsonl`, `findings/<repo>/<card>.jsonl`, `verify/`, `proofs/<fp>/`, `selected/`, `ran.tsv`, `ledger.tsv`, `merged.jsonl`, `notes.jsonl`, `coverage.md`, `diff.md`, `synthesis/`, `report.md`, `tasks.jsonl`, `sent.jsonl`.

## The `audit-*:` lines

The list and values are in `/audit:setup`: `audit-runtime`, `audit-os`, `audit-repos`, `audit-wiki`, `audit-tasks`, `audit-security`, `audit-report`, `audit-depth`, `audit-services`.
