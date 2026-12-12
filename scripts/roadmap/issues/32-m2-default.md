---
key: m2-default
issue: 31
title: Default event model, cross-default and acceleration
milestone: M2 — Recovery & waterfall engine
labels: type:task,area:engine
parent: f-m2
---
## Context

A default changes contractual relationships: it can trigger acceleration of several obligations at once (#1 §2.D, #3 §4.3).

## Scope

- `DefaultEvent` kinds: payment default, covenant breach, insolvency proceeding (receivership, administration, liquidation) — modelled in the `scenario` `.mox` package, executed by the engine
- Cross-default and acceleration rules per obligation → claim amounts at the default date
- Interface for ACTUS-derived exposure (filled in by M4); native computation for non-ACTUS obligations

## Acceptance criteria

- [ ] Default on one loan accelerates cross-defaulted obligations in tests
- [ ] Claim amounts at default reproducible from inputs

## Depends on

- {{m1-fixtures}}
- {{m1-bridge}}
- {{m0-waterfall}}

## References

- #1 §2.D · #3 §4.3

Part of {{f-m2}} · Epic {{epic}}
