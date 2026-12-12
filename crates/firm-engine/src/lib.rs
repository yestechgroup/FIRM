//! Recovery and waterfall engine: default and acceleration, asset realisation, distribution primitives, secured pools, unsecured/subordinated/equity classes, guarantees, intercreditor arrangements and the explanation trace.
//!
//! Hand-written, pure Rust: no I/O, no clock, no randomness; results derive
//! from inputs alone. Money is `rust_decimal::Decimal`, dates are `chrono`.
//!
//! Implemented so far: the distribution primitives ([`distribute`], #33),
//! whose semantics and rounding rule are fixed by ADR-004 and whose
//! invariants are catalogued in ADR-007. The pipeline stages follow in M2
//! (#31, #32, #34-#40).

pub mod distribute;
mod units;

pub use distribute::{
    by_class, cap, pro_rata, sequential, Claim, Distribution, DistributionError, Payment,
};
