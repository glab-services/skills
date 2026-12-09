---
agent: mapper
cost: m
---

# phase/map

Write the map of one repo. Every check card reads it, so keep it short and true: at most about 150 lines.

## Inputs

`repo:`, `sha:`, `clone:`, `output:` (`<run>/maps/<repo>.md`).

## What to find

Read the manifests, the entry points, the config, the CI files and the tests, not every file. Use Grep and Glob widely before you read.

- **Stack:** languages, frameworks, the package managers and lockfiles.
- **Entry points:** HTTP routes, RPC and GraphQL, CLI commands, queue consumers, scheduled jobs, webhooks received. Name the files that declare them.
- **Trust boundaries:** where unauthenticated input arrives; where auth is enforced (middleware, decorators, policies).
- **Data stores:** databases, caches, queues, object storage; schema and migration folders.
- **Sensitive paths:** money (payments, balances, invoices), auth (login, sessions, roles), personal data.
- **Outbound calls:** other services and third-party APIs, with the client code.
- **Tests:** the command to run them (from `AGENTS.md`, `Makefile`, `package.json`, CI), and the local services they need.
- **CI, containers, infra:** the files.
- **Areas:** the top-level parts a reviewer would split the repo into (a service, a package, a top-level folder), each with its paths and line count.

## Surfaces

Pick the surfaces the repo shows evidence of, from this set only:

`auth db schema migrations money pii webhooks uploads parsers outbound jobs concurrency time frontend ci containers infra service`

A surface goes in only with a file that shows it. `service` means a long-running process. `parsers` means untrusted data is deserialized or parsed beyond JSON. `concurrency` means shared state written by parallel workers or requests.

## Output

The file starts with these lines, exactly, which `audit.sh` reads:

```
repo: <repo>
sha: <sha>
lines: <n>
surfaces: <surfaces, space-separated>
test-command: <command, or none>
```

Then one section per item above (`## Stack`, `## Entry points`, `## Trust boundaries`, `## Data stores`, `## Sensitive paths`, `## Outbound`, `## Tests`, `## CI and infra`), `## Areas` as a table `| area | paths | lines |`, and `## Surfaces` with one line per surface: the surface and the file that shows it.

No findings: a map describes, it does not judge. Something alarming goes in your report's `note:` line.
