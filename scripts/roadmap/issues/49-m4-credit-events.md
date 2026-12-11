---
key: m4-credit-events
issue: 48
title: Pass FIRM default events to ACTUS as credit events
milestone: M4 — ACTUS integration
labels: type:task,area:actus
parent: f-m4
---
## Context

After default/acceleration the contract's behaviour changes; actus-rs moves contract performance via `RiskFactorProvider::observed_credit_events` (SI-015).

## Scope

- `RiskFactorProvider` implementation backed by the FIRM scenario's default events
- Post-default contractual state and cash flows available to analytics

## Acceptance criteria

- [ ] Accelerated contract shows the expected performance change in tests

## Depends on

- {{m4-ead}}

## References

- actus-rs `risk.rs` · #3 §5

Part of {{f-m4}} · Epic {{epic}}
