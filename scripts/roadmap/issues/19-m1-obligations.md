---
key: m1-obligations
issue: 21
title: Model financial obligations and capital instruments in .mox
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Loans, bonds, leases, trade and statutory obligations, plus equity classes forming the capital structure (#3 §4.1, #1 §2.A).

## Scope

- `obligations` domain (`model/obligations/obligations.mox`, package `firm.obligations`): `FinancialObligation` (obligor, principal `Decimal`, ISO 4217 currency, accrued interest, maturity, optional ACTUS terms `Json` per ADR-006)
- Align with ACTUS (dictionary 1.4 as vendored by actus-rs: contract type, role and performance codelists; term names for the amounts and dates kept as columns) and ISO securities identification (ISIN, CFI)
- `InstrumentKind` enum: loan, bond, lease, subordinated debt, mezzanine, convertible debt, preferred equity, ordinary equity, contingent liability, trade, statutory
- `Holding` class for multi-holder obligations (bond holders, syndicates)
- Not here: ranking (priority arrangements, {{m1-priority}}) and secured/unsecured (security interests, {{m1-security}})

## Acceptance criteria

- [ ] Model compiles and `just generate` succeeds
- [ ] Generated DDL, DTOs, CRUD endpoints, UI pages and CLI commands exist for the new classes
- [ ] The area's examples round-trip through the generated API (testkit / hurl)
- [ ] #1 §2.A capital structure table expressible

## Depends on

- {{m1-entities}}

## References

- #1 §2.A · #3 §4.1

Part of {{f-m1}} · Epic {{epic}}
