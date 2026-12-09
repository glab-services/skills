---
agent: checker
surfaces: [always]
needs: []
priority: 2
cost: s
cap: 15
depth: standard
---

# security/crypto

## Look for

Weak or misused cryptography: MD5 or SHA-1 for security, ECB mode, fixed or reused IVs and nonces, keys or salts in code, `Math.random` or similar for tokens, home-made crypto, TLS verification turned off.

## Real or false

A hash used only as a cache key or checksum is not a crypto finding.

## Proof

The call and what it protects. Tokens or passwords at risk `high`; hardening `low`.
