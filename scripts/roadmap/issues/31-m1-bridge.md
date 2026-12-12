---
key: m1-bridge
issue: 62
title: firm-model bridge: generated domain types → engine graph
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

The pure engine works on a deterministic in-memory graph (ADR-003). The bridge builds it from the generated domain-types crate, whether the data comes from the repositories (server) or JSON (tests, WASM).

## Scope

- Typed IDs over generated uuids; `BTreeMap`-based node and edge tables
- Load a whole `FinancialStructure` aggregate from generated DTOs / repositories
- Load from and save to JSON for fixtures and WASM
- No database, async or framework dependencies in `firm-model` itself

## Acceptance criteria

- [ ] Round-trip test: fixture → domain types → graph → domain types is lossless
- [ ] Graph construction is deterministic (property test)

## Depends on

- {{m1-generate}}
- {{m0-graph}}

## References

- ADR-003 · #3 §8.3

Part of {{f-m1}} · Epic {{epic}}
