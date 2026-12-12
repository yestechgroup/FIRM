//! Financial structure model: bridge from the generated domain types to the engine's deterministic, temporal in-memory graph; as_of snapshots; derived claims; structural validation.
//!
//! Hand-written, pure Rust: no I/O, no clock, no randomness; results derive
//! from inputs alone. Money is `rust_decimal::Decimal`, dates are `chrono`.
//!
//! Implemented so far:
//!
//! - [`priority`]: resolution of priority arrangements into ranking classes
//!   for a distribution, and detection of contradictory arrangements (#26).
//! - [`provenance`]: provenance kinds, per-result provenance summaries and
//!   the missing-provenance check (#28).
//!
//! Still to come: the bridge (#62), derived claims (#22), `as_of`
//! snapshots (#27) and structural validation (#29).

pub mod priority;
pub mod provenance;
