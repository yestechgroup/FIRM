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

- `codegraph init firm` (mox-first) at codegraph rev ≥ `1e399fb`: `firm-graph` wrapper, `domains.toml`, `classifier.toml`, `profiles.toml` (full stack, Postgres, `ops_backend`), `extension-points.toml`, `ops/testkit`, justfile
- Replace the starter todo model with the FIRM layout: `model/*.mox`, `design/firm.ddd`, empty `model/firm_api.rosetta` (functions) and `cli.ifml` (commands); justfile `generate` passes `--mox-files`, `--rosetta-files` and `--ifml-files`
- `.gitignore` ignoring `generated/` except the write-once files (block from codegraph `gitignore.tera`)
- Hand-written crate skeletons as workspace members: `firm-model`, `firm-engine`, `firm-rules`, `firm-analytics`, `firm-actus`, `firm-wasm`; wired into the generated app via `extra_dependencies`
- Workspace lints for hand-written crates (`unsafe_code = forbid`, clippy), `rustfmt.toml`, `deny.toml`; toolchain from codegraph's `rust-toolchain.toml`
- GitHub Actions: `just generate` → drift check → fmt → clippy `-D warnings` → build → test → cargo-deny; `codegraph doctor`
- `README.md` stub, `CONTRIBUTING.md` (never edit `generated/` except the write-once files), `docs/adr/000-template.md`, `CHANGELOG.md`

## Acceptance criteria

- [ ] `codegraph doctor` passes
- [ ] `just generate` then `cargo build`/`cargo test` pass
- [ ] CI green on a PR

## Depends on

- {{m0-codegraph}}

## References

- [magick93/codegraph](https://github.com/magick93/codegraph) (README, `docs/systems-and-generators.md`, `docs/pherolang-upgrade.md`)
- [yestechgroup/pherolang](https://github.com/yestechgroup/pherolang)
- [codegraph `docs/custom-endpoints.md`](https://github.com/magick93/codegraph/blob/master/docs/custom-endpoints.md)
- actus-rs repo layout

Part of {{f-m0}} · Epic {{epic}}
