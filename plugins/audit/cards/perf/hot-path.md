---
agent: checker
surfaces: [service]
needs: []
priority: 3
cost: m
cap: 15
depth: standard
---

# perf/hot-path

## Look for

Work in the request path that should not be there: blocking I/O on an event loop, network calls inside loops, heavy CPU (image, PDF, crypto, big JSON) done inline, synchronous calls that could be batched or queued, logging large objects per request.

## Real or false

Admin or rare paths are lower severity; say how often the path runs when the code shows it.

## Proof

The call and why it is slow at expected load. In a main path `high`.
