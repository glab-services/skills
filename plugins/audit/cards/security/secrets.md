---
agent: scanner
surfaces: [always]
needs: []
priority: 1
cost: s
cap: 15
depth: quick
---

# security/secrets

## Look for

Secrets in the repo and its history: keys, tokens, passwords, private keys, DSNs with passwords, `.env` files committed. Run the repo's own scanner if it has one, else `gitleaks` or `trufflehog` when installed, else search for known key patterns and high-entropy strings in config. Include `git log -p` history when the dispatch allows the time.

## Real or false

Test fixtures with fake keys and documented example values are not findings; say why you dropped them. A secret removed from the tree but still in history is still a finding.

## Proof

Kind and place only: `AWS key in config/prod.env:3`, or `in history, commit <sha>, path`. Never the value. Live-looking production keys `critical`; others `high`.
