---
key: m1-entities
title: Model legal entities and group structure
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Companies, subsidiaries, parents, guarantors, lenders, trustees and other relevant entities (#3 §4.1).

## Scope

- `LegalEntity` with typed ID, name, kind, jurisdiction, optional LEI
- Ownership/control edges (parent–subsidiary, % ownership) with effective dates
- Roles are derived from relationships, not stored flags

## Acceptance criteria

- [ ] Group structures with multiple subsidiaries representable
- [ ] Unit tests + serde round-trip

## Depends on

- {{m0-domain}}
- {{m0-graph}}
- {{m0-workspace}}

## References

- #3 §4.1 · #1 §3

Part of {{f-m1}} · Epic {{epic}}
