---
key: m0-workspace
issue: 19
title: Scaffold FIRM as a codegraph consumer project
milestone: M0 — Foundations & architecture
labels: type:task,area:infra
parent: f-m0
---
## Context

Set up the repository per ADR-008 so modelling and engine work can start. Hand-written crates keep actus-rs conventions: pure core (no I/O, clock or randomness), `rust_decimal`, `chrono`, `thiserror`, `serde`.

## Scope

- `codegraph init firm` (mox-first): `firm-graph` wrapper, `domains.toml`, `classifier.toml`, `profiles.toml` (full stack, Postgres, `ops_backend`), `extension-points.toml`, starter `model/`, `ops/testkit`, justfile
- Replace the starter todo model with an empty FIRM package layout (`model/*.mox`, `design/firm.ddd`)
- Hand-written crate skeletons as workspace members: `firm-model`, `firm-engine`, `firm-rules`, `firm-analytics`, `firm-actus`, `firm-wasm` — depending on the generated domain-types crate where needed
- Workspace lints for hand-written crates (`unsafe_code = forbid`, clippy), `rustfmt.toml`, `deny.toml`; toolchain pinned per ADR-008
- GitHub Actions: `just generate` → drift check → fmt → clippy `-D warnings` → build → test → cargo-deny; `codegraph doctor`
- `README.md` stub, `CONTRIBUTING.md` (never edit `generated/`), `docs/adr/000-template.md`, `CHANGELOG.md`

## Acceptance criteria

- [ ] `codegraph doctor` passes
- [ ] `just generate` then `cargo build`/`cargo test` pass
- [ ] CI green on a PR

## Depends on

- {{m0-codegraph}}

## References

- [magick93/codegraph](https://github.com/magick93/codegraph) (README, `docs/systems-and-generators.md`, `docs/pherolang-upgrade.md`)
- [yestechgroup/pherolang](https://github.com/yestechgroup/pherolang)
- actus-rs repo layout

Part of {{f-m0}} · Epic {{epic}}
