---
agent: checker
surfaces: [auth, money]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# security/abuse

## Look for

Endpoints an attacker can call in a loop: login, password reset, signup, OTP and SMS sending, invites, search, anything that costs money (SMS, email, AI calls, payments), with no rate limit, no captcha, no lockout, or a limit keyed on something the attacker controls.

## Real or false

A limit in the gateway or WAF counts if the repo or its infra config shows it.

## Proof

The endpoint and the missing limit. Unlimited paid calls or OTP brute force `high`.
