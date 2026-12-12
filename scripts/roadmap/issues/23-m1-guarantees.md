---
key: m1-guarantees
issue: 25
title: Model guarantees and credit support in .mox
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Distinguish who owes the money from who ultimately bears the loss (#1 §2.C).

## Scope

- `credit_support` package: `Guarantee` (guarantor, beneficiary, `refers FinancialObligation[]` covered, cap, conditions, effective dates)
- `CreditSupport` (letters of credit, cash collateral) with minimal attributes
- Guarantee claims against the guarantor's estate are derived in `firm-model`

## Acceptance criteria

- [ ] Model compiles and `just generate` succeeds
- [ ] Generated DDL, DTOs, CRUD endpoints, UI pages and CLI commands exist for the new classes
- [ ] The area's examples round-trip through the generated API (testkit / hurl)
- [ ] Parent guarantee of a subsidiary loan (#1 §2.C) and a guarantee covering multiple obligations round-trip

## Depends on

- {{m1-obligations}}

## References

- #1 §2.C · #3 §4.1

Part of {{f-m1}} · Epic {{epic}}
