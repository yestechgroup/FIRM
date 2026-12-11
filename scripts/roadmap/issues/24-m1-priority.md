---
key: m1-priority
issue: 26
title: Model priority arrangements, subordination and intercreditor agreements in .mox
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Seniority is a relationship between claims conditional on entity, asset pool, jurisdiction and proceedings — not an enum on a loan (#1 §2.A, §3).

## Scope

- `priority` package: `PriorityArrangement` (senior, junior, relation enum ranks-ahead / ranks-equal / subordinated, context: entity, pool, jurisdiction, agreement, effective dates, conditions, legal basis)
- `IntercreditorAgreement` containing arrangements, with parties
- Hand-written resolution in `firm-model`: ordered ranking classes for a pool and context

## Acceptance criteria

- [ ] Model compiles and `just generate` succeeds
- [ ] Generated DDL, DTOs, CRUD endpoints, UI pages and CLI commands exist for the new classes
- [ ] The area's examples round-trip through the generated API (testkit / hurl)
- [ ] Two creditors pari passu generally but one prioritised over a specific asset (#1 §2.A) resolves correctly
- [ ] Contradictory arrangements detected (feeds validation)

## Depends on

- {{m1-security}}
- {{m1-guarantees}}

## References

- #1 §2.A, §3 · #3 §4.1

Part of {{f-m1}} · Epic {{epic}}
