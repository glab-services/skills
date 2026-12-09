---
agent: checker
surfaces: [uploads]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# security/uploads

## Look for

File uploads: type checked by extension or client header only; no size limit; the user's filename used in a path; files served from the app's origin (stored XSS); archives unpacked without limits (zip bombs, traversal); images passed to libraries with known parsing bugs.

## Real or false

Uploads to object storage with server-chosen names and a separate download origin are mostly safe; check the remaining limits.

## Proof

The upload handler and what is missing. Code execution or traversal `critical`; unlimited size `medium`.
