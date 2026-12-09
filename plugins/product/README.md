# product

The product lead for Claude Code. You talk a feature through with it, and it writes the feature as a short epic page on a GitHub wiki: what and why, who it is for, what is in and out of scope, and a *Done when* list a person can check. A `ready` epic is what the `project` lead turns into issues.

Every skill and workflow, in full: [`docs/features/product.md`](../../docs/features/product.md).

## Requirements

- Claude Code (CLI or desktop app), on Linux with bash.
- `git` with push access to the wiki, and `gh` logged in to GitHub.
- A GitHub repo whose wiki holds the epics. GitHub cannot clone a wiki with no page yet, so create its first page in the browser once.

## Install

1. Add the marketplace once per machine. It is public, so no access is needed:
   ```bash
   claude plugin marketplace add glab-services/skills
   ```
2. Install the plugin, in the product repo (the one whose wiki holds the epics):
   ```bash
   claude plugin install product@glab-services
   ```
3. Later: `claude plugin update product@glab-services`.

To try it without installing: `claude --plugin-dir ./plugins/product`.

## Set up

On first use the product lead asks where the epics live, unless `AGENTS.md` already has the line:

```
product-wiki: <owner>/<repo>
```

- One repo with several products → that repo's wiki, pages named `<product>: <epic>`.
- Several repos, one product → one wiki you agree on.
- One repo, one product → its own wiki.

It then writes the wiki's Home page (the products, repos and epics with their status) and adds the `product-wiki:` line to each related repo's `AGENTS.md` through a pull request, so the project lead finds the epics too.

## Use it

Start a session in the product repo and talk:

```
> Customers want to pause a subscription for up to three months.
```

The product lead asks what it needs to know, one question at a time, and writes the epic:

```
# Pause a subscription
Status: draft
Milestone:

## What and why
## Who it is for
## In scope
## Out of scope
## Done when
- A customer can pause an active subscription for 1 to 3 months from their account page.
## Open questions
```

When every *Done when* line can be checked by a person, the open questions are answered, and *Out of scope* names what a reader would assume is in, it marks the epic `ready` and tells you it can go to the project lead. In the code repo, `/project:lead` builds it and writes the milestone link back on the epic.

The page says what the product must do, never how to build it.

## What it never does

- Write code or dispatch agents.
- Put secrets, hosts, customer data or real personal data on a page.
- Merge into `main` or a release branch without your word, or force-push.

## When something goes wrong

- **The wiki cannot be cloned:** it has no page yet. Create one on GitHub, then ask again.
- **The project lead does not find the epic:** the code repo's `AGENTS.md` lacks `product-wiki:`; merge the product lead's PR that adds it.
