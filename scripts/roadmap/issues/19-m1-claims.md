---
key: m1-claims
title: Model claims against entities and asset pools
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

A creditor's claim against an entity or an asset pool is distinct from the underlying obligation (#1 §3).

## Scope

- `Claim` derived from obligations (and guarantees) with claimant, debtor/pool, eligible amount
- Claim amounts computed at a given date (principal + accrued + fees/costs where eligible)
- Assignment of claims over time

## Acceptance criteria

- [ ] Claims can be enumerated for an entity `as_of` a date
- [ ] Tests cover assigned claims

## Depends on

- {{m1-obligations}}

## References

- #1 §3

Part of {{f-m1}} · Epic {{epic}}
