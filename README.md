# skills

A public Claude Code plugin marketplace, `glab-services`: teams of Claude Code sessions for deciding what to build, building it, testing it and auditing it.

## Plugins

| Plugin | What it is | Install where | Guide |
|---|---|---|---|
| `product` | The product lead: talk a feature through, and it writes a short epic page on a GitHub wiki, ready for the project lead. | the product repo | [`plugins/product`](plugins/product/README.md) |
| `project` | The project workflow: a manager session runs a planner, a developer, a reviewer and a committer through plan → develop → review → commit → push; a lead writes issues in a milestone and merges each manager's PR. | each code repo | [`plugins/project`](plugins/project/README.md) |
| `test` | Manual QA: `/test:unit`, `/test:e2e` and `/test:regression`, each in its own tester agent, each ending in a short verdict. | each code repo | [`plugins/test`](plugins/test/README.md) |
| `audit` | A full audit of a product and its repos, on any git host: security, logic, performance, reliability, test gaps and drift from the epics, with verified findings and the top fixes. | the folder you run audits from | [`plugins/audit`](plugins/audit/README.md) |

How the plugins work together, and a longer description of each: [`plugins/README.md`](plugins/README.md). Every skill, agent and workflow: [`docs/features/`](docs/features/).

## Requirements

Linux with bash. macOS is not supported, except by `audit`, which accepts macOS with bash 4.4 or newer, untested. Each plugin's guide lists the tools it needs.

## Install

1. Add the marketplace once:
   ```bash
   claude plugin marketplace add glab-services/skills
   ```
2. Install what you use, where you use it:
   ```bash
   claude plugin install product@glab-services   # in the product repo
   claude plugin install project@glab-services   # in a code repo
   claude plugin install test@glab-services      # in a code repo, optional
   claude plugin install audit@glab-services     # where you run audits
   ```

`claude plugin update <plugin>@glab-services` fetches a newer version.

**For a team,** set `extraKnownMarketplaces` (`"glab-services": {"source": {"source": "github", "repo": "glab-services/skills"}}`) and `enabledPlugins` (`"project@glab-services": true`) in managed settings or a repo's `.claude/settings.json`.

To try a plugin without installing, from a clone of this repo: `claude --plugin-dir ./plugins/<plugin>`. Pass the plugin's folder, not the repo root.

## Layout

| Path | What it is |
|---|---|
| `.claude-plugin/marketplace.json` | lists the plugins |
| `plugins/` | the plugins; `plugins/README.md` describes them, each folder's `README.md` says how to install and use it |
| `docs/features/` | one reference page per plugin: every skill, agent and workflow |
