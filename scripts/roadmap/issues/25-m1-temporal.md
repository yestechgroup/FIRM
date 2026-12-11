---
key: m1-temporal
issue: 27
title: Temporal model: effective dates in .mox and as_of(date) in firm-model
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

The structure must be reconstructable at any date: security registered/discharged, claims assigned, guarantees expiring (#3 §8.4, #1 §3).

## Scope

- Effective-from/to `Date` fields on all relationship classes in `.mox`, with DD5 invariant effective-from ≤ effective-to
- `FinancialStructure::as_of(date) -> Snapshot` in `firm-model`: immutable, validated view over the bridged graph
- Dated change events (new debt, repayment, asset sale, valuation update) for monitoring (#3 §7 step 6) — generated domain events where available

## Acceptance criteria

- [ ] Snapshot before/after a security discharge differs as expected
- [ ] Property test: as_of is deterministic and idempotent

## Depends on

- {{m1-priority}}
- {{m1-bridge}}

## References

- #3 §7 step 6, §8.4 · #1 §3

Part of {{f-m1}} · Epic {{epic}}
