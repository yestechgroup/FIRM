//! Scenarios, stress tests and credit metrics (recovery rate, LGD, EAD, ECL, LTV, coverage, DSCR/ICR, concentration).
//!
//! Hand-written, pure Rust: no I/O, no clock, no randomness; results derive
//! from inputs alone. Money is `rust_decimal::Decimal`, dates are `chrono`.
//!
//! Skeleton created by the scaffold task (#19). Implemented in M3 (#41-#45).
