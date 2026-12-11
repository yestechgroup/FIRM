---
key: m1-claims
issue: 22
title: Derive claims against entities and asset pools (firm-model)
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

A creditor's claim against an entity or an asset pool is distinct from the underlying obligation (#1 §3). Claims are derived at run time from obligations, holdings and guarantees — not stored in the generated schema.

## Scope

- `Claim` type in hand-written `firm-model`: claimant, debtor/pool, eligible amount, source obligation/guarantee
- Claim amounts at a given date (principal + accrued + eligible fees/costs)
- Assignment of claims over time via effective-dated `Holding`s

## Acceptance criteria

- [ ] Claims can be enumerated for an entity `as_of` a date
- [ ] Tests cover assigned claims

## Depends on

- {{m1-obligations}}
- {{m1-bridge}}

## References

- #1 §3

Part of {{f-m1}} · Epic {{epic}}
