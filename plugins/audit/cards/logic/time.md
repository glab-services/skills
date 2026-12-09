---
agent: checker
surfaces: [time]
needs: []
priority: 2
cost: m
cap: 15
depth: standard
---

# logic/time

## Look for

Time zones and calendars: local server time stored as if UTC; dates compared as strings; daylight-saving gaps and repeats in schedules; "end of month", leap years, week numbers; expiry checked with the client's clock; durations computed from wall-clock time.

## Real or false

Libraries that handle zones correctly count only when the code passes zones to them.

## Proof

The code and a date that breaks it (the DST change night, Feb 29, 31st). Billing or access on the wrong day `high`.
