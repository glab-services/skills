# `product` — reference

The raw facts of the `product` plugin. How to install and use it is in `plugins/product/README.md`.

## Entry points

| You type | Session | Does |
|---|---|---|
| (nothing; loads at session start) | a product session | `product:manager` talks features through and writes epics |

## Skills

| Skill | Invoked by | Arguments | Does | Reads | Writes |
|---|---|---|---|---|---|
| `manager` | loaded at the start of a product session | — | talk features through, write one epic page per feature, mark it `ready` | `AGENTS.md` `product-wiki:`, the wiki | wiki pages and Home, the `product-wiki:` line in each related repo (through a PR) |

No agents, no hooks. It writes no code and dispatches nothing.

## Workflow: an epic

1. **Find the wiki:** `product-wiki: <owner>/<repo>` in `AGENTS.md`. Without it, agree one with the user: one repo with several products → that repo's wiki, pages `<product>: <epic>`; several repos for one product → one agreed wiki; one repo, one product → its own wiki. Record it on the wiki's Home page and as `product-wiki:` in each related repo's `AGENTS.md`.
2. **Talk it through** with the user until the scope is clear.
3. **Write the page**, as a git repo: `git clone https://github.com/<owner>/<repo>.wiki.git`, edit `<Page-name>.md`, commit, push. A wiki with no page yet needs its first page made on GitHub by hand.
4. **Mark it `ready`** only when every *Done when* line can be checked by a person, *Open questions* is empty or answered, and *Out of scope* names what a reader would assume is in.
5. **Hand over:** the project lead (`/project:lead`) turns a ready epic into issues and writes the milestone link back on its `Milestone:` line. `/audit:lead` can read the same pages as the product's epics.

## The epic page

```
# <Epic name>
Status: draft | ready | in progress | done
Milestone: <link, once the project lead makes one>

## What and why
## Who it is for
## In scope
## Out of scope
## Done when
- <a result someone can check>
## Open questions
```

## Never

Secrets, hosts, customer data or real personal data on a page; a merge into `main` or a release branch without the user's word; a force-push.
