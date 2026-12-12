---
key: m4-ead
issue: 47
title: Exposure at default from ACTUS contract state
milestone: M4 — ACTUS integration
labels: type:task,area:actus
parent: f-m4
---
## Context

Calculate exposures at different points in time from contractual evolution (#1 §7 phase 3).

## Scope

- Evaluate the contract up to the default date; read notional outstanding and accrued interest from `ContractState`
- Feed claim amounts into the M2 default model
- Exposure profile over time (for choosing default dates in scenarios)

## Acceptance criteria

- [ ] EAD for a PAM/ANN matches the actus-rs event schedule at sample dates
- [ ] Engine uses ACTUS EAD when a contract is linked, native otherwise

## Depends on

- {{m4-adapter}}
- {{m2-default}}

## References

- #1 §5, §7 · #3 §5

Part of {{f-m4}} · Epic {{epic}}
