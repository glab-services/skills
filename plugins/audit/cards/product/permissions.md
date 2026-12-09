---
agent: deep-checker
surfaces: [auth]
needs: [epics]
priority: 1
cost: l
cap: 15
depth: quick
---

# product/permissions

## Look for

The role model the epics describe (who may see, change, approve, pay) against what the code enforces, across repos:
- an action an epic reserves for a role that the code lets others do;
- a role the epics name that the code does not know;
- a check enforced in one service and missing in another that exposes the same action.

## Real or false

Trace from the entry point to the store. A check in the UI only is no check. A check by a service the request always passes through counts, if you can name it.

## Proof

The epic line, the entry point and the missing or wrong check. Severity follows `security/authz`: another user's data or money `critical`, a privileged action `high`.
