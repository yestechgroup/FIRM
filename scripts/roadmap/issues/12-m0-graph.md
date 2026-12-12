---
key: m0-graph
issue: 14
title: ADR-003: Runtime graph over generated domain types
milestone: M0 — Foundations & architecture
labels: type:adr,area:model
parent: f-m0
---
## Context

#3 §8.2 and §10 Q3: is a graph appropriate and how should it be implemented? codegraph's own property graph exists only at generation time; at run time we have generated domain types and Postgres. The engine needs a typed, temporal, deterministic graph with the relationships from #1 §3 (BORROWS_FROM, SECURED_BY, GUARANTEED_BY, RANKS_AHEAD_OF, …).

## Scope

- In-memory typed graph in `firm-model` (arena + typed IDs + `BTreeMap` edge tables) built from generated domain types
- Mapping from generated uuid identities and `refers`/`contains` fields to typed graph edges
- Temporal semantics: effective-from/to on nodes and edges, `as_of(date)` snapshots
- Determinism: stable iteration order; no I/O, clock or randomness in the graph or engine
- Loading paths: from the generated repositories (server side) and from JSON (tests, WASM)
- Persistence is provided by the generated layer; the engine never touches the database

## Acceptance criteria

- [ ] `docs/adr/003-runtime-graph.md` accepted
- [ ] Relationship catalogue with direction, cardinality, required context and the `.mox` field each edge comes from

## Depends on

- {{m0-domain}}

## References

- #1 §3 · #3 §8.2, §8.4, §10 Q3

Part of {{f-m0}} · Epic {{epic}}
