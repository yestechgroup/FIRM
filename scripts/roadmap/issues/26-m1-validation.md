---
key: m1-validation
title: Structural validation, JSON format and JSON Schema
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

The model must be machine-readable and reject inconsistent structures before execution.

## Scope

- Validation: dangling references, ownership cycles, conflicting priorities, currency mismatches, secured obligations without assets, negative amounts
- Stable JSON format (serde) with versioned schema; generate JSON Schema (e.g. `schemars`)
- Errors are typed and point to the offending element

## Acceptance criteria

- [ ] Invalid fixtures produce specific errors
- [ ] Schema published under `schemas/` and checked in CI for drift

## Depends on

- {{m1-temporal}}
- {{m1-provenance}}

## References

- #3 §8.1

Part of {{f-m1}} · Epic {{epic}}
