---
key: m1-fixtures
issue: 30
title: Canonical example structures (seed data + engine fixtures)
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Shared fixtures used by every later milestone's tests and the demo, available both in the running app and to pure engine tests.

## Scope

- #1 §4: property $1m (sold $700k, $50k costs), Bank A $600k 1st, Bank B $250k 2nd, Bank C $300k unsecured
- #3 §3: Business A vs Business B (same totals, different structure)
- #3 §7: issuer with existing secured/unsecured/subordinated debt, multiple assets, competing security interests, a parent guarantee, plus the proposed $2m bond
- #1 §2.A capital structure table (senior secured … equity)
- Delivered as codegraph seed data (`seed.toml`) and as JSON fixtures in `fixtures/` for engine tests

## Acceptance criteria

- [ ] Fixtures load into the running app and validate
- [ ] Same fixtures load into the engine graph via the bridge
- [ ] Expected outcomes documented

## Depends on

- {{m1-validation}}
- {{m1-generate}}

## References

- #1 §2.A, §4 · #3 §3, §7

Part of {{f-m1}} · Epic {{epic}}
