---
key: m2-invariants
issue: 40
title: Invariant suite: property tests, Kani proofs and golden tests
milestone: M2 — Recovery & waterfall engine
labels: type:task,area:verification
parent: f-m2
---
## Context

Enforce the ADR-007 invariant catalogue end to end.

## Scope

- proptest generators for random valid structures and scenarios
- Engine-level properties: conservation, no over-recovery, priority respected, no double distribution, determinism
- Kani proofs for primitives; CI job
- Golden tests for all canonical fixtures

## Acceptance criteria

- [ ] All INV-* invariants covered by at least one automated check
- [ ] CI runs property tests and proofs

## Depends on

- {{m2-trace}}
- {{m0-verification}}

## References

- #1 §4 · #3 §8.7

Part of {{f-m2}} · Epic {{epic}}
