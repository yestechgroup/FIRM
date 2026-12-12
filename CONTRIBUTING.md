# Contributing to FIRM

## The one rule: change the model, not the generated code

Everything under `generated/` is produced by codegraph from the model and
is overwritten by `just generate`. Never edit it by hand. Instead:

| You want to change… | Edit… |
|---|---|
| An entity, field, enum or relationship | `model/<domain>/<domain>.mox` |
| An aggregate, repository, typed query or invariant | `model/<domain>/<domain>.ddd` (from #60) |
| An analysis endpoint's signature | `model/firm_api.rosetta`, plus its binding in `domains.toml` |
| An analysis endpoint's behaviour | `generated/src/domain/<domain>/functions/manual.rs` (write-once, versioned), keeping it thin and calling into `crates/firm-*` |
| A CLI command | `cli.ifml` |
| Financial logic | `crates/firm-*` |
| Which generators run | `profiles.toml` |

Overriding codegraph templates (`--template-dir`) is a last resort. If you
find yourself needing it, raise it first, since overrides drift on every
codegraph upgrade.

## Hand-written crates

The `crates/firm-*` crates follow the same conventions as
[actus-rs](https://github.com/yestechgroup/actus-rs):
- **Pure:** no I/O, no clock, no randomness. Results derive from inputs
  alone.
- **Money:** `rust_decimal::Decimal` with checked arithmetic. **Dates:**
  `chrono`. **Errors:** `thiserror`. No panics on any input.
- **Deterministic:** iteration order is stable (`BTreeMap`, sorted IDs).
- **Tested:** unit tests, property tests for invariants, golden tests for
  the canonical fixtures.

## Before you push

```sh
just generate && just migrate && just check-generated && just api
cargo fmt --all --check
cargo clippy --workspace --all-targets -- -D warnings
just test
```

## Decisions

Significant design decisions are recorded as ADRs in `docs/adr/`. Copy
`000-template.md`.

## Upgrading codegraph

codegraph is pinned by git rev in `Cargo.toml`. The Rust toolchain in
`rust-toolchain.toml` follows codegraph's. Bump both together, deliberately:
re-run `codegraph init` into a scratch directory to see template changes,
regenerate, and run `just doctor`.
