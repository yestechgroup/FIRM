---
key: m0-verification
issue: 18
title: ADR-007: Verification strategy and financial invariants
milestone: M0 — Foundations & architecture
labels: type:adr,area:verification
parent: f-m0
---
## Context

#3 §8.7 and §10 Q7: which invariants should be formally specified and verified? #1 §4 lists candidate properties and suggests Creusot; actus-rs uses Kani and property tests.

## Scope

- Invariant catalogue: distributions ≤ proceeds; no claim > entitlement; no asset distributed twice; lower rank gets nothing while enforceable higher rank unsatisfied; Σ distributions = proceeds − permitted deductions − residual; determinism
- Tooling decision: Kani (bounded model checking, matches actus-rs) vs Creusot (deductive) for the distribution primitives
- Property tests (proptest) and golden tests for every engine stage
- Where each invariant is enforced: types, runtime checks, tests, proofs

## Acceptance criteria

- [ ] `docs/adr/007-verification.md` accepted with the invariant catalogue (IDs INV-001…)
- [ ] CI job plan for proofs agreed

## Depends on

- {{m0-waterfall}}

## References

- #1 §4 · #3 §8.3, §8.7, §10 Q7

Part of {{f-m0}} · Epic {{epic}}
