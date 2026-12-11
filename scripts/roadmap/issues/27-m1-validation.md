---
key: m1-validation
issue: 29
title: Validation: generated checks, DD5 invariants and structural validation
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

The model must reject inconsistent structures before execution. Field-level checks come from the model; graph-level checks are hand-written.

## Scope

- Field constraints in `.mox` → generated garde validation and 422 errors
- DD5 invariants in `.ddd`: non-negative amounts, currency consistency, effective-date ordering
- Hand-written structural validation in `firm-model`: dangling references, ownership cycles, conflicting priorities, secured obligations without assets
- Contract: generated OpenAPI is the published schema; checked for drift in CI

## Acceptance criteria

- [ ] Invalid fixtures produce specific, typed errors pointing at the offending element
- [ ] OpenAPI drift check in CI

## Depends on

- {{m1-temporal}}
- {{m1-provenance}}
- {{m1-ddd}}

## References

- #3 §8.1

Part of {{f-m1}} · Epic {{epic}}
