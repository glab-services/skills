---
agent: checker
surfaces: [always]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# perf/memory

## Look for

Memory that grows without bound: in-process caches and maps with no eviction, listeners or timers added per request and never removed, whole files, exports or result sets loaded into memory, buffers kept after use, goroutines, threads or promises that never end.

## Real or false

Bounded structures (LRU with a size, per-request scope) are fine; name the bound.

## Proof

The structure and what makes it grow. A leak in a long-running service `critical`.
