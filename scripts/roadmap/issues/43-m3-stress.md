---
key: m3-stress
issue: 42
title: Scenario/stress runner and comparison
milestone: M3 — Scenarios & risk metrics
labels: type:task,area:analytics
parent: f-m3
---
## Context

Explore how changes in financial circumstances affect creditor outcomes (#3 §4.5).

## Scope

- Run one structure under many scenarios; base vs stress delta per creditor/obligation
- Built-in examples: property −20%, recovery period 6→24 months (time value of recoveries), higher costs
- Sensitivity sweep over one parameter (used by the explorer sliders)

## Acceptance criteria

- [ ] Comparison report for the #3 §7 issuer
- [ ] Recovery-period extension reduces discounted recovery (test)

## Depends on

- {{m3-scenario}}

## References

- #3 §4.5 · #1 §7 phase 4

Part of {{f-m3}} · Epic {{epic}}
