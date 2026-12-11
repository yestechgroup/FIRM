---
key: m2-intercreditor
issue: 37
title: Apply intercreditor and contractual subordination during distribution
milestone: M2 — Recovery & waterfall engine
labels: type:task,area:engine
parent: f-m2
---
## Context

Intercreditor agreements can reorder entitlements among parties (e.g. turnover of subordinated recoveries to senior creditors).

## Scope

- Contractual subordination and turnover provisions applied after statutory distribution
- Agreement-scoped: only parties to the agreement are affected

## Acceptance criteria

- [ ] Turnover example: subordinated lender's recovery redirected to senior until senior is satisfied
- [ ] Non-parties unaffected (test)

## Depends on

- {{m2-unsecured}}

## References

- #1 §2.A · #3 §4.1, §4.3

Part of {{f-m2}} · Epic {{epic}}
