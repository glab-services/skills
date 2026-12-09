---
agent: checker
surfaces: [money]
needs: []
priority: 1
cost: m
cap: 15
depth: standard
---

# logic/money

## Look for

Money handled with binary floats; rounding done in several places or at the wrong step; currencies mixed or assumed; totals computed on the client and trusted; discounts, taxes or refunds that can go negative or exceed the original; minor units confused with major.

## Real or false

Decimal types, integer minor units and one rounding helper used everywhere are the safe pattern; say where it is broken.

## Proof

The calculation and an example amount that comes out wrong. Wrong amounts charged or paid `critical`; display only `medium`.
