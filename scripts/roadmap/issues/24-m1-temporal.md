---
key: m1-temporal
title: Temporal model and as_of(date) snapshots
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

The structure must be reconstructable at any date: security registered/discharged, claims assigned, guarantees expiring (#3 §8.4, #1 §3).

## Scope

- Effective-from/to on all relationship edges and dated attributes
- `FinancialStructure::as_of(date) -> Snapshot` producing an immutable, validated view
- Change log of dated events (new debt, repayment, asset sale, valuation update) to support monitoring (#3 §7 step 6)

## Acceptance criteria

- [ ] Snapshot before/after a security discharge differs as expected
- [ ] Property test: as_of is deterministic and idempotent

## Depends on

- {{m1-priority}}
- {{m1-guarantees}}

## References

- #3 §7 step 6, §8.4 · #1 §3

Part of {{f-m1}} · Epic {{epic}}
