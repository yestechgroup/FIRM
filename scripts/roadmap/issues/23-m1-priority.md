---
key: m1-priority
title: Model priority arrangements, subordination and intercreditor agreements
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Seniority is a relationship between claims conditional on entity, asset pool, jurisdiction and proceedings — not an enum on a loan (#1 §2.A, §3).

## Scope

- `PriorityArrangement` edges: ranks-ahead-of / ranks-equal-to / subordinated-to with context (entity, pool, jurisdiction, agreement, effective dates, conditions, legal basis)
- `IntercreditorAgreement` grouping arrangements with parties
- Resolution query: ordered ranking classes of claims for a given pool and context

## Acceptance criteria

- [ ] Two creditors pari passu generally but one prioritised over a specific asset (#1 §2.A) resolves correctly
- [ ] Contradictory arrangements detected (feeds validation)

## Depends on

- {{m1-claims}}
- {{m1-security}}

## References

- #1 §2.A, §3 · #3 §4.1

Part of {{f-m1}} · Epic {{epic}}
