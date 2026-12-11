---
key: m1-fixtures
title: Canonical example structures (fixtures)
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Shared fixtures used by every later milestone's tests and the demo.

## Scope

- #1 §4: property $1m (sold $700k, $50k costs), Bank A $600k 1st, Bank B $250k 2nd, Bank C $300k unsecured
- #3 §3: Business A vs Business B (same totals, different structure)
- #3 §7: issuer with existing secured/unsecured/subordinated debt, multiple assets, competing security interests, a parent guarantee, plus the proposed $2m bond
- #1 §2.A capital structure table (senior secured … equity)

## Acceptance criteria

- [ ] Fixtures live in `fixtures/` as JSON, validate, and have documented expected outcomes

## Depends on

- {{m1-validation}}

## References

- #1 §2.A, §4 · #3 §3, §7

Part of {{f-m1}} · Epic {{epic}}
