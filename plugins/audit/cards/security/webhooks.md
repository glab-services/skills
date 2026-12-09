---
agent: checker
surfaces: [webhooks]
needs: []
priority: 1
cost: m
cap: 15
depth: standard
---

# security/webhooks

## Look for

Incoming webhooks and callbacks (payments, git hosts, chat, any partner):
- no signature check, or a check after the body was used;
- comparison that is not constant-time;
- no timestamp or replay window; no dedupe of event ids;
- the raw body changed (parsed and re-serialized) before the signature is checked.

## Real or false

The provider's SDK verifying for you counts, when it runs before the handler acts.

## Proof

The handler and the missing step. Unsigned webhooks that move money or grant access `critical`; replay only `high`.
