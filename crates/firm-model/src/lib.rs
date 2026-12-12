//! Financial structure model: bridge from the generated domain types to the engine's deterministic, temporal in-memory graph; as_of snapshots; derived claims; structural validation.
//!
//! Hand-written, pure Rust: no I/O, no clock, no randomness; results derive
//! from inputs alone. Money is `rust_decimal::Decimal`, dates are `chrono`.
//!
//! Skeleton created by the scaffold task (#19). Implemented in #62 (bridge), #22, #27, #29.
