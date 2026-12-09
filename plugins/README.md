# The plugins

Four plugins, each a team of Claude Code sessions with one job. Each folder's `README.md` says how to install and use it; `docs/features/<plugin>.md` lists every skill, agent and workflow.

## How they fit together

```
product ──epics──▶ project ──PRs into stage──▶ test (before a release)
                      ▲
audit ──top fixes, as issues──┘
```

- **`product`** decides *what* to build and writes it as epics on a wiki.
- **`project`** builds it: a lead turns an epic into issues, and one manager per repo builds them.
- **`test`** checks it, on request or as the project lead's last step before `main`.
- **`audit`** looks at what was built, across all repos, and sends what it finds back as tasks.

Install only what you use, where you use it: `product` in the product repo, `project` and `test` in each code repo, `audit` in the folder you run audits from.

## `project` — the project workflow

For building software in a code repo. Your session becomes a **manager** that runs four agents: a **planner** (opus) writes a short plan and opens its GitHub issue, a **developer** (sonnet) builds it and runs the repo's gate, a **reviewer** (sonnet) checks the diff against the plan, and a **committer** (haiku) commits in Conventional Commits. The manager runs the gate itself once on the final tree, then pushes.

Every task is **weighed in points** — areas touched, *Done when* items, contracts changed, unknowns, sensitive data — and the weight picks the path: the manager does a tiny change itself, a medium one goes through the whole pipeline, and a heavy one is split. **Sensitive** work (data, formats, authorization, secrets, money) always gets your approval of the plan and a second, blind reviewer.

For a bigger piece of work, a **lead** session agrees the scope with you, writes weighed issues in one milestone, and reviews and merges each pull request into a stage branch; **one manager per repo** takes the issues in batches with `/project:next`. A handoff comment on each issue lets any session, on any machine, continue a task. Docs are written once per batch. Nothing reaches `main` without your word. It also ships `plain`, an output style for short, plain answers.

→ [`project/README.md`](project/README.md)

## `product` — the product lead

For deciding what to build. You talk a feature through with the product lead, and it writes a short **epic page** on a GitHub wiki: what and why, who it is for, in and out of scope, a *Done when* list a person can check, and open questions. It marks an epic `ready` only when it is clear enough to build, and records the wiki in each code repo's `AGENTS.md` so the project lead finds it. It writes no code. One skill, no agents.

→ [`product/README.md`](product/README.md)

## `test` — manual QA

For checking code on request. `/test:unit` runs the tests of what you changed, writes missing tests for a file, or reproduces a bug as a failing test. `/test:e2e` starts the repo's local services, runs its end-to-end suite or one flow, or turns an issue into an e2e test. `/test:regression` runs the full suite and reruns its failures on `origin/main`, so you see which are new. Each runs in its own **tester** agent (sonnet), edits only test files, and returns a verdict of at most 15 lines. The project lead runs e2e and regression before a release.

→ [`test/README.md`](test/README.md)

## `audit` — the audit team

For a full audit of a product and all its repos, on any git host: security, logic, performance, reliability, test gaps, and drift from the epics. A **lead** agrees with you how many **managers** run in parallel and how much of your plan's limit the audit may use, maps the repos, shows the cost of each depth, and launches the managers (CLI in the background, or desktop sessions you approve). Managers hand **54 cards** — small, single-purpose checks and steps — to **10 agents** on the cheapest model that fits: haiku for mechanical scans, sonnet for most checks, opus for authorization, races, state and the final synthesis. Every critical and high finding is challenged by a **verifier** that tries to disprove it, usually with a proof script. The result is a report, a risk map, chains of findings that are worse together, and the ten fixes worth doing first, sent to GitHub, GitLab, Bitbucket, Jira, Linear or a file only on your word. Nothing in the audited code is changed.

→ [`audit/README.md`](audit/README.md)
