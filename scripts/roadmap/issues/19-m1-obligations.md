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

- `obligations` package: `FinancialObligation` (obligor, principal `Decimal`, currency, accrued interest, maturity, optional ACTUS terms `Json` per ADR-006)
- `InstrumentKind` enum: loan, bond, lease, subordinated debt, mezzanine, preferred equity, ordinary equity, contingent liability, trade, statutory
- `Holding` class for multi-holder obligations (bond holders, syndicates)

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
