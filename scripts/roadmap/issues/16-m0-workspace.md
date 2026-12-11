---
key: m0-workspace
title: Scaffold Cargo workspace, CI and contribution docs
milestone: M0 — Foundations & architecture
labels: type:task,area:infra
parent: f-m0
---
## Context

Set up the repository so implementation work can start. Mirror actus-rs conventions: pure core (no I/O, clock or randomness), `rust_decimal`, `chrono`, `thiserror`, `serde`, MSRV pinned.

## Scope

- Workspace crates: `firm-model`, `firm-engine`, `firm-rules`, `firm-analytics`, `firm-actus`, `firm-cli`, `firm-wasm`, `firm-server` (empty skeletons with crate docs)
- Workspace lints (`unsafe_code = forbid`, clippy pedantic subset), `rustfmt.toml`, `clippy.toml`, `deny.toml`
- GitHub Actions: fmt, clippy `-D warnings`, test, cargo-deny, MSRV job
- `README.md` stub, `CONTRIBUTING.md`, `docs/adr/000-template.md`, `CHANGELOG.md`

## Acceptance criteria

- [ ] `cargo build --workspace` and `cargo test --workspace` pass
- [ ] CI green on a PR

## References

- #3 §8 · actus-rs repo layout

Part of {{f-m0}} · Epic {{epic}}
