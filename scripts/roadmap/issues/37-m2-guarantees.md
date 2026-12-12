---
key: m2-guarantees
issue: 36
title: Guarantee recourse and multi-entity recovery
milestone: M2 — Recovery & waterfall engine
labels: type:task,area:engine
parent: f-m2
---
## Context

If the borrower defaults, the beneficiary has recourse to the guarantor, whose own estate may be distressed (#1 §2.C).

## Scope

- Guarantee claims enter the guarantor's estate waterfall (respecting caps and conditions)
- Combined recovery per creditor across borrower and guarantor without exceeding the claim
- Order-independent, deterministic multi-entity evaluation (no circular double recovery)

## Acceptance criteria

- [ ] Parent-guarantee example shows improved recovery for the beneficiary
- [ ] Total recovery ≤ claim (property test)

## Depends on

- {{m2-unsecured}}

## References

- #1 §2.C · #3 §4.3

Part of {{f-m2}} · Epic {{epic}}
