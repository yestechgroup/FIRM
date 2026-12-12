---
key: m0-codegraph
issue: 59
title: ADR-008: Adopt codegraph + Pherolang as the model source and generator
milestone: M0 — Foundations & architecture
labels: type:adr,area:infra
parent: f-m0
---
## Context

We want to model FIRM's entities in Pherolang and generate as much of the boilerplate as possible with [magick93/codegraph](https://github.com/magick93/codegraph). codegraph ingests `.mox` / `.ddd` / `.rosetta` / `.ifml` into a property graph and runs ~90 generators selected by `profiles.toml`: Postgres DDL + SeaORM, repositories, command/query services, axum REST API + OpenAPI, a framework-free domain-types crate, SvelteKit UI, CLI, Playwright specs, seed data and the `codegraph-ops` testkit. Custom endpoints and their CLI commands are supported without editing generated code ([codegraph `docs/custom-endpoints.md`](https://github.com/magick93/codegraph/blob/master/docs/custom-endpoints.md)). This ADR records how FIRM uses it.

## Scope

- Generated vs hand-written boundary: CRUD/persistence/API/UI/CLI boilerplate generated; engine, rules, analytics, ACTUS adapter and explorer visualisations hand-written
- Model sources: one folder per codegraph domain under `model/` (`model/<domain>/<domain>.mox` entities, `<domain>.ddd` design), analysis endpoints as `func`s in `model/firm_api.rosetta` (functions only), CLI commands in `cli.ifml`
- Custom endpoints: **manual HTTP functions** (`domains.toml` `[functions."Run"] implementation = "manual"`, `exposure = "http"`) — route `POST /api/v1/{domain}/{fn}`, OpenAPI, inherited auth/RLS, typed `ManualImpls` trait, write-once `functions/manual.rs` + `provide.rs`. Inputs/outputs are primitives, codelists or entities, so run results are modelled as entities
- Fallback only for what cannot be modelled (streaming, uploads): `custom_routes = true` + write-once `handwritten_routes.rs`
- Hand-written `firm-*` crates reach the generated app through `[profiles.default.meta] extra_dependencies`
- Versioning: `generated/` is gitignored except codegraph's write-once files (`functions/manual.rs`, `functions/provide.rs`, `api/*/handwritten_routes.rs`), un-ignored per codegraph's `gitignore.tera`; CI regenerates and fails on drift
- Rule: never edit other files under `generated/`; `--template-dir` shadowing is a last resort
- Pins: codegraph rev ≥ `1e399fb` (custom-endpoints fix, #1030/#1031) and the `phero-*` rev it carries; Rust toolchain follows codegraph's `rust-toolchain.toml`; upgrades are deliberate and checked with `codegraph doctor`
- Generator profile for v0.1 (full stack, Postgres, ops, entity UI, CLI; gRPC/Workers/AT Protocol off)
- Identities: generated uuids wrapped in typed IDs by `firm-model`; Decimal via `codegraph_stdlib.Decimal` → `rust_decimal`
- Risk: codegraph/pherolang API churn — mitigated by pinning and the drift check

## Acceptance criteria

- [ ] `docs/adr/008-codegraph-pherolang.md` accepted
- [ ] Generated/hand-written table agreed and mirrored in the epic and ROADMAP.md
- [ ] Pins, versioning and upgrade policy recorded

## Depends on

- {{m0-standards}}

## References

- [magick93/codegraph](https://github.com/magick93/codegraph) (README, `docs/systems-and-generators.md`, `docs/pherolang-upgrade.md`)
- [yestechgroup/pherolang](https://github.com/yestechgroup/pherolang)
- [codegraph `docs/custom-endpoints.md`](https://github.com/magick93/codegraph/blob/master/docs/custom-endpoints.md)
- #3 §8

Part of {{f-m0}} · Epic {{epic}}
