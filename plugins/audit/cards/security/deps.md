---
agent: scanner
surfaces: [always]
needs: []
priority: 1
cost: s
cap: 15
depth: quick
---

# security/deps

## Look for

Known vulnerabilities in dependencies, with the repo's own ecosystem tool: `npm audit`/`pnpm audit`, `pip-audit`, `govulncheck`, `cargo audit`, `bundle audit`, `osv-scanner` when installed. Read the lockfiles; never change them.

## Real or false

A vulnerable function never called (govulncheck reports this) or a dev-only package is lower severity; say so. When no tool is installed or the database cannot be reached, report it as skipped, not as clean.

## Proof

The package, version, advisory id, and the fixed version. Severity from the advisory, lowered one step when not reachable.
