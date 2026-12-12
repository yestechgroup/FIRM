---
key: m2-primitives
issue: 33
title: Core distribution primitives: sequential, pro-rata, caps, residual
milestone: M2 — Recovery & waterfall engine
labels: type:task,area:engine,area:verification
parent: f-m2
---
## Context

The building blocks every waterfall stage uses. Must conserve value exactly with a deterministic rounding rule (ADR-004).

## Scope

- `distribute_sequential`, `distribute_pro_rata` (within ranking class), cap by entitlement, residual pass-through
- Deterministic remainder allocation in minor units
- Pure functions over `Decimal` with no panics on any input

## Acceptance criteria

- [ ] Property tests: Σ out + residual = in; no recipient > entitlement; ordering respected; determinism
- [ ] Kani harnesses for the primitives (bounded) per ADR-007

## Depends on

- {{m0-waterfall}}
- {{m0-verification}}
- {{m0-workspace}}

## References

- #1 §4 invariants 1–4

Part of {{f-m2}} · Epic {{epic}}
