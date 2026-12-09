---
agent: scanner
cost: s
---

# phase/epics

Turn the product wiki's epic pages into rows the product cards can read.

## Inputs

`clone:` (the wiki, cloned by `phase/fetch`), `output:` (`<run>/epics.jsonl`).

## Steps

An epic page has a `# <name>` title, a `Status:` line and the sections `## In scope`, `## Out of scope` and `## Done when`. Pages without a `## Done when` section are not epics: skip them.

For each epic page, write one row per bullet of those three sections:

```json
{"epic":"<name from the title>","page":"<file, relative to the wiki>","status":"<the Status: value>","kind":"done","text":"<the bullet, as written>"}
```

`kind` is `done`, `in` or `out` for *Done when*, *In scope* and *Out of scope*. Write each row with `jq -nc`. Copy the text; never rewrite or judge it.

## Report

`epics: <n>  rows: <done d, in i, out o>`, the output path, and the pages you skipped with the reason.
