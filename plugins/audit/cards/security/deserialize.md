---
agent: checker
surfaces: [parsers]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# security/deserialize

## Look for

Untrusted data deserialized into objects: Java and .NET serialization, Python `pickle`, YAML `load` without the safe loader, PHP `unserialize`, Ruby `Marshal`, XML with external entities (XXE), JSON libraries with polymorphic type handling turned on.

## Real or false

Data the server signed and only it writes is lower risk; say so when the signature is checked first.

## Proof

The input and the call. Untrusted input reaching it `critical`.
