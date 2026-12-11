---
key: m0-codegraph
issue: 59
title: ADR-008: Adopt codegraph + Pherolang as the model source and generator
milestone: M0 — Foundations & architecture
labels: type:adr,area:infra
parent: f-m0
---
## Context

We want to model FIRM's entities in Pherolang and generate as much of the boilerplate as possible with [magick93/codegraph](https://github.com/magick93/codegraph). codegraph ingests `.mox` / `.ddd` (and `.ifml`, `.rosetta`, JSON Schema) into a property graph and runs ~90 generators selected by `profiles.toml`: Postgres DDL + SeaORM, repositories, command/query services, axum REST API + OpenAPI, a framework-free domain-types crate, SvelteKit UI, CLI, Playwright specs, seed data and the `codegraph-ops` testkit. This ADR fixes how FIRM uses it.

## Scope

- Generated vs hand-written boundary: CRUD/persistence/API/UI/CLI boilerplate generated; engine, rules, analytics, ACTUS adapter and explorer visualisations hand-written
- Pins: codegraph git rev, `phero-*` rev it carries, Rust toolchain (codegraph pins 1.100.1 in `rust-toolchain.toml`) — and the upgrade policy (deliberate bumps, `codegraph doctor`)
- Repository layout: `model/`, `design/`, config tomls, `firm-graph` wrapper, `generated/`, hand-written `crates/firm-*`, `ops/testkit`
- Whether `generated/` is committed or built in CI; drift check either way
- Rule: never edit `generated/` — extend via `--template-dir` shadowing, lifecycle hooks, extension points, or hand-written crates (hr-specs pattern)
- How hand-written crates depend on the generated domain-types crate (path dep vs moving it to a workspace member)
- Generator profile for v0.1 (full stack, Postgres, ops, entity UI, CLI; gRPC/Workers/AT Protocol off)
- Risks: codegraph/pherolang API churn, Decimal/Date mapping (`codegraph_stdlib.Decimal` → `rust_decimal`), uuid identities vs FIRM typed IDs

## Acceptance criteria

- [ ] `docs/adr/008-codegraph-pherolang.md` accepted
- [ ] Generated/hand-written table agreed and mirrored in the epic and ROADMAP.md
- [ ] Pins and upgrade policy recorded

## Depends on

- {{m0-standards}}

## References

- [magick93/codegraph](https://github.com/magick93/codegraph) (README, `docs/systems-and-generators.md`, `docs/pherolang-upgrade.md`)
- [yestechgroup/pherolang](https://github.com/yestechgroup/pherolang)
- #3 §8

Part of {{f-m0}} · Epic {{epic}}
