//! ACTUS integration over actus-rs: obligations linked to ACTUS contracts, exposure at default, credit events, contractual cash flows.
//!
//! Hand-written, pure Rust: no I/O, no clock, no randomness; results derive
//! from inputs alone. Money is `rust_decimal::Decimal`, dates are `chrono`.
//!
//! Skeleton created by the scaffold task (#19). Implemented in M4 (#46-#50), ADR-006 #17.
