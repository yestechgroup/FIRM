---
key: m1-obligations
title: Model financial obligations and capital instruments
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Loans, bonds, leases, trade and statutory obligations, plus equity classes forming the capital structure (#3 §4.1, #1 §2.A).

## Scope

- `FinancialObligation` (obligor, obligee(s), principal, currency, accrued interest, maturity, optional ACTUS contract reference)
- `CapitalInstrument` kinds: loan, bond, lease, subordinated debt, mezzanine, preferred and ordinary equity, contingent liability
- Syndicated/multi-holder obligations (bond holders) with holdings

## Acceptance criteria

- [ ] #1 §2.A capital structure table expressible
- [ ] Unit tests + serde round-trip

## Depends on

- {{m1-entities}}

## References

- #1 §2.A · #3 §4.1

Part of {{f-m1}} · Epic {{epic}}
