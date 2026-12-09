---
agent: checker
surfaces: [always]
needs: []
priority: 1
cost: m
cap: 15
depth: standard
---

# security/injection

## Look for

User input reaching an interpreter without a safe API:
- SQL and NoSQL built by string concatenation or interpolation;
- shell commands (`exec`, `system`, `subprocess` with `shell=True`, backticks);
- templates rendered from user strings; HTML output without escaping (XSS);
- file paths joined from input (traversal), including archive extraction;
- LDAP, XPath, regex built from input (ReDoS).

## Real or false

Follow the value from the entry point to the sink. A parameterized query, an allow-list, or an escaping helper on the whole path makes it safe; name it and move on.

## Proof

Source `file:line`, sink `file:line`, and the input that breaks out. Reachable without login `critical`, after login `high`.
