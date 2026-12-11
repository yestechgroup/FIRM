---
key: m1-guarantees
title: Model guarantees and credit support
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Distinguish who owes the money from who ultimately bears the loss (#1 §2.C).

## Scope

- `Guarantee`: guarantor, beneficiary, covered obligations (one-to-many), cap, conditions, effective dates
- Other `CreditSupport` placeholders (letters of credit, cash collateral) with minimal attributes
- Guarantee claims become claims against the guarantor's estate

## Acceptance criteria

- [ ] Parent guarantee of a subsidiary loan (#1 §2.C) representable
- [ ] Guarantee covering multiple obligations tested

## Depends on

- {{m1-claims}}

## References

- #1 §2.C · #3 §4.1

Part of {{f-m1}} · Epic {{epic}}
