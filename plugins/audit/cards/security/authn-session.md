---
agent: deep-checker
surfaces: [auth]
needs: []
priority: 1
cost: l
cap: 15
depth: quick
---

# security/authn-session

## Look for

Login and sessions:
- password storage (fast hashes, no salt, plain text), reset flows (guessable or long-lived tokens, account enumeration);
- tokens: no expiry, no revocation on logout or password change, JWT `alg` not pinned, secrets in code;
- cookies without `Secure`, `HttpOnly`, `SameSite`; CSRF on state-changing requests with cookie auth;
- CORS that reflects any origin with credentials;
- MFA or verification steps that can be skipped.

## Real or false

Name the framework default when it already protects; check that it is not turned off in config.

## Proof

The config line or code path, and the request that shows it. Account takeover `critical`; a missing hardening flag `medium`.
