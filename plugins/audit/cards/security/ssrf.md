---
agent: checker
surfaces: [outbound]
needs: []
priority: 1
cost: m
cap: 15
depth: standard
---

# security/ssrf

## Look for

The server fetching a URL or host that a user controls: webhooks the user registers, image or file imports, link previews, PDF renderers, proxies. Check for:
- no allow-list of hosts or schemes;
- redirects followed to internal addresses;
- DNS resolved once for the check and again for the fetch;
- access to cloud metadata addresses and private ranges.

## Real or false

A fixed host from config is not SSRF. A user-chosen path on a fixed host can still be, when it reaches an internal API.

## Proof

The input, the fetch call, and the missing check. Reaching internal services or metadata `critical`, otherwise `high`.
