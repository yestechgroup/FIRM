---
key: m1-entities
issue: 20
title: Model legal entities and group structure in .mox
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Companies, subsidiaries, parents, guarantors, lenders, trustees and other relevant entities (#3 §4.1).

## Scope

- `entities` package: `LegalEntity` (name, kind enum, jurisdiction, optional LEI)
- `Ownership` class (parent, subsidiary, % ownership, effective dates) — roles derive from relationships, not stored flags
- Group structures with multiple subsidiaries

## Acceptance criteria

- [ ] Model compiles and `just generate` succeeds
- [ ] Generated DDL, DTOs, CRUD endpoints, UI pages and CLI commands exist for the new classes
- [ ] The area's examples round-trip through the generated API (testkit / hurl)

## Depends on

- {{m0-domain}}
- {{m0-workspace}}

## References

- #3 §4.1 · #1 §3

Part of {{f-m1}} · Epic {{epic}}
