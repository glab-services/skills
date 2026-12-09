# project

The project workflow for Claude Code. Your session becomes a manager that runs four agents — a planner, a developer, a reviewer and a committer — through plan → develop → review → commit → push, and checks the result itself before it pushes. Every task is weighed in points, so a small fix skips the planner and a heavy one is split. For a bigger piece of work, a lead session writes GitHub issues in one milestone and reviews each manager's pull request.

Every skill, agent and workflow, in full: [`docs/features/project.md`](../../docs/features/project.md).

## Requirements

- Claude Code (CLI or desktop app), on Linux with bash.
- `git`, and `gh` logged in to GitHub (`gh auth login`). Every GitHub call goes through `gh api`.
- `jq`, for `/project:next`.
- A code repo on GitHub. A stage branch (default `stage`) if you use a lead.

## Install

1. Add the marketplace once per machine. It is public, so no access is needed:
   ```bash
   claude plugin marketplace add glab-services/skills
   ```
2. Install the plugin, in the code repo:
   ```bash
   claude plugin install project@glab-services
   ```
3. Later, to get a newer version:
   ```bash
   claude plugin update project@glab-services
   ```

To try it without installing, from a clone of the marketplace: `claude --plugin-dir ./plugins/project`.

**For a team,** add to the repo's `.claude/settings.json` (or managed settings) `"extraKnownMarketplaces": {"glab-services": {"source": {"source": "github", "repo": "glab-services/skills"}}}` and `"enabledPlugins": {"project@glab-services": true}`.

## Set up a repo

Nothing is required. Three optional lines in the repo's `AGENTS.md` make sessions faster and steadier:

```
Gate line: make lint test
Stage branch: stage
product-wiki: <owner>/<repo>
```

- **`Gate line:`** is the one shell line that proves the repo is green. Without it the manager works it out at session start (from `Makefile`, `package.json`, CI) and suggests the line.
- **Stage branch** is where managers' pull requests land; only you merge it into `main`.
- **`product-wiki:`** is where the `product` plugin writes epics, so the lead can read them.

The plugin keeps its working files in `plan/`, which must be ignored by git; the manager adds `/plan/` to `.gitignore` if it is missing.

## Use it

### One task, in one session

Just ask. The manager loads at session start and sizes your request:

```
> The retry in the payments client never backs off. Fix it.
```

- **A question** gets an answer.
- **A small change** (about 20 lines, nothing a caller relies on) the manager makes itself, runs the gate and commits.
- **A medium one** goes planner → developer → reviewer → commit → docs → gate → push, each stage announced in one line, like `fix-retry · review · SHIP`.
- **A big one** (6 points or more) is split into parts, each its own task.
- **Sensitive work** (stored data, schemas, formats, authorization, secrets, money) waits for you to approve the plan, and gets a second, blind reviewer.

Each task gets a GitHub issue and a branch like `fix/57-timeout-retry`. To work on an existing issue: `/project:issue <owner>/<repo>#57`.

**Pausing.** Say "pause": the manager commits, pushes its branch, and leaves a handoff comment on the issue. A new session continues from it with `/project:issue`.

### A milestone, with a lead and managers

1. **Lead session:** `/project:lead`. Talk the scope through (or point it at a `ready` epic). It writes one milestone of weighed issues, each with *Goal*, *Done when* and *Depends on*.
2. **One manager session per repo:** `/project:next "<milestone>"`. It takes the next ready issue, builds it, and opens a pull request into stage. It keeps one PR open at a time, and builds a batch of at most 5 issues or 10 points per session, then asks for a fresh session. To keep it checking while it waits: `/loop 10m /project:next "<milestone>"`.
3. **Lead:** `/project:lead review "<milestone>"` reviews and merges each green PR into stage, or sends it back with a short list of changes. `/project:lead status "<milestone>"` answers managers' questions.
4. **Lead, at the end:** `/project:lead final "<milestone>"` runs the `test` plugin's e2e and regression checks on stage (without that plugin the lead says so and stops), turns failures into new issues, and when all is green offers the stage → `main` pull request. Merging it is your call.

### Other commands

| Command | When |
|---|---|
| `/project:plan [task]` | you want a short plan written in the session itself |
| `/project:commit [paths]` | commit finished work in Conventional Commits |
| `/project:push [remote]` | push, after seeing what goes where |
| `/project:docs [#<n> …] [<branch>]` | write the docs for finished work: changed folders' `README.md` and `STRUCTURE.md`, the specs and feature pages |

### Simple replies

The plugin ships `plain`, an output style for short, plain answers. Turn it on with `/config` → *Output style*, or `"outputStyle": "project:plain"` in settings.

## What it never does

- Push or merge into `main` or a release branch without your word, or force-push.
- Commit `plan/`.
- Put secrets, hosts or real data in an issue, comment or commit.
- Claim a result it did not run.

## When something goes wrong

- **"no working agreement":** the repo has no `AGENTS.md`. Add one with a `Gate line:`.
- **The gate is red after the review:** the manager fixes it once and reruns; it tells you what is left.
- **Review still says FIX after one fix round:** the manager stops and shows you the findings; you decide.
- **`/project:next` says WAIT:** your open PR or question waits for the lead.
- **Two managers on one repo:** don't. Each writes the docs for its batch, and two would rewrite the same pages.
