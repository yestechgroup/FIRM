//! WebAssembly bindings to the engine for instant re-runs in the explorer.
//!
//! Hand-written, pure Rust: no I/O, no clock, no randomness; results derive
//! from inputs alone. Money is `rust_decimal::Decimal`, dates are `chrono`.
//!
//! Skeleton created by the scaffold task (#19). Implemented in #52.
