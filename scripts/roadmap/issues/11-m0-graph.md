---
key: m0-graph
title: ADR-003: Graph representation of the financial structure
milestone: M0 — Foundations & architecture
labels: type:adr,area:model
parent: f-m0
---
## Context

#3 §8.2 and §10 Q3: is a graph appropriate and how should it be implemented? #1 §3 proposes typed relationships (BORROWS_FROM, OWES_UNDER, SECURED_BY, GRANTED_BY, GUARANTEED_BY, RANKS_AHEAD_OF, RANKS_EQUAL_TO, SUBORDINATED_TO, COVERED_BY, NETTED_WITH, ENFORCED_AGAINST, RECOVERED_FROM) that are temporal and contextual.

## Scope

- Evaluate in-memory typed property graph (arena + typed IDs + edge tables) vs `petgraph` vs external graph DB
- Temporal semantics: effective-from/to on nodes and edges, `as_of(date)` snapshots
- Determinism: stable iteration order (e.g. `BTreeMap`/sorted IDs)
- Serialization format (JSON) and schema strategy
- Persistence explicitly deferred: core stays pure (no I/O)

## Acceptance criteria

- [ ] `docs/adr/003-graph-representation.md` accepted
- [ ] Relationship catalogue with direction, cardinality and required context

## Depends on

- {{m0-domain}}

## References

- #1 §3 · #3 §8.2, §8.4, §10 Q3

Part of {{f-m0}} · Epic {{epic}}
