//! Recovery and waterfall engine: default and acceleration, asset realisation, distribution primitives, secured pools, unsecured/subordinated/equity classes, guarantees, intercreditor arrangements and the explanation trace.
//!
//! Hand-written, pure Rust: no I/O, no clock, no randomness; results derive
//! from inputs alone. Money is `rust_decimal::Decimal`, dates are `chrono`.
//!
//! Skeleton created by the scaffold task (#19). Implemented in M2 (#31-#40).
