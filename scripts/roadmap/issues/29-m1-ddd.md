---
key: m1-ddd
issue: 60
title: Design the FinancialStructure aggregate in .ddd
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

The `.ddd` design turns the `.mox` classes into an application: aggregates, repositories, services, invariants and errors (pherolang DD1–DD9).

## Scope

- Per-domain `.ddd` files next to their `.mox` (e.g. `model/entities/entities.ddd`)
- `FinancialStructure` aggregate root (one issuer analysis workspace) and membership of entities, obligations, assets, security interests, guarantees, arrangements. These live in different domains, so deciding where the root lives and how it reaches across domains (by `refers`) is part of this design
- Modules and repositories, DD9 typed queries (obligations by obligor, security interests by asset, valuations by date)
- DD5 invariants and DD7 error vocabulary
- `domains.toml` bounded context(s) and entity roles

## Acceptance criteria

- [ ] Design compiles; generated services and repositories reflect the aggregate boundary
- [ ] Invariant violations surface as typed API errors

## Depends on

- {{m1-priority}}
- {{m1-provenance}}

## References

- #3 §4.1 · [magick93/codegraph](https://github.com/magick93/codegraph) `docs/pherolang-upgrade.md` (DD1–DD9)

Part of {{f-m1}} · Epic {{epic}}
