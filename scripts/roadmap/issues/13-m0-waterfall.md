---
key: m0-waterfall
issue: 15
title: ADR-004: Waterfall representation and execution model
milestone: M0 — Foundations & architecture
labels: type:adr,area:engine
parent: f-m0
---
## Context

#3 §10 Q4 and #1 §4: recovery waterfalls should be first-class, declaratively defined and executed against scenarios; a DSL is a candidate.

## Scope

- Declarative waterfall spec (data, serde) vs Rust builder vs DSL — recommend data-first with a DSL deferred
- Execution pipeline: default → acceleration → realisation → costs → per-pool secured distribution → deficiency claims → preferential → unsecured → subordinated → equity residual
- Primitives: sequential, pro-rata within class, caps, residual
- Rounding policy for pro-rata allocation (deterministic remainder allocation)
- Explanation trace shape

## Acceptance criteria

- [ ] `docs/adr/004-waterfall-execution.md` accepted with the pipeline diagram and primitive semantics
- [ ] Rounding/remainder rule specified so conservation holds exactly

## Depends on

- {{m0-domain}}

## References

- #1 §4 · #3 §4.3, §10 Q4

Part of {{f-m0}} · Epic {{epic}}
