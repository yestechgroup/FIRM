//! Distribution primitives: the building blocks every waterfall stage uses
//! (ADR-004, #33).
//!
//! - [`sequential`]: pay claims strictly in order.
//! - [`pro_rata`]: share among claims of equal rank, in proportion to them.
//! - [`by_class`]: pay ranking classes in order, pro-rata within each class.
//!   The other two are special cases of it.
//! - [`cap`]: limit an entitlement (a maximum secured amount, a guarantee
//!   cap).
//!
//! Whatever is not distributed is returned as the residual, to pass to the
//! next stage; nothing is lost and nothing is created.
//!
//! # Rounding
//!
//! Money is divided in whole minor units of the currency, given by `scale`
//! (2 for USD: cents; 0 for JPY). Every input amount must be a whole number
//! of minor units: FIRM never rounds an input silently. Pro-rata shares are
//! rounded down to the minor unit and the units left over, fewer than the
//! number of recipients, go one each to the recipients with the largest
//! remainders, ties going to the smallest key. So:
//!
//! - distributions plus residual equal the amount available, exactly;
//! - no claim is paid more than its entitlement;
//! - each pro-rata payment is within one minor unit of the exact share;
//! - the result does not depend on the order the claims are listed in.
//!
//! # Errors
//!
//! The functions never panic. Negative amounts, amounts finer than the minor
//! unit, duplicate keys and out-of-range sizes are reported as
//! [`DistributionError`].

use std::collections::BTreeSet;

use rust_decimal::prelude::ToPrimitive;
use rust_decimal::Decimal;
use thiserror::Error;

use crate::units;

/// The largest `scale` accepted: 10^18 minor units per major unit.
pub const MAX_SCALE: u32 = 18;

/// A claim to a share of an amount: who is claiming (`key`) and the most
/// they can receive (`entitlement`).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Claim<K> {
    /// Identifies the claimant. Keys must be unique within one call; their
    /// order breaks ties in pro-rata rounding.
    pub key: K,
    /// The most the claimant can receive, in major units of the currency.
    pub entitlement: Decimal,
}

impl<K> Claim<K> {
    /// A claim for `entitlement`.
    pub fn new(key: K, entitlement: Decimal) -> Self {
        Self { key, entitlement }
    }

    /// A claim for `claim`, limited to `limit` when there is one.
    pub fn capped(key: K, claim: Decimal, limit: Option<Decimal>) -> Self {
        Self::new(key, cap(claim, limit))
    }
}

/// What one claim received.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Payment<K> {
    /// The claimant.
    pub key: K,
    /// What it was entitled to.
    pub entitlement: Decimal,
    /// What it received: never more than `entitlement`.
    pub paid: Decimal,
}

impl<K> Payment<K> {
    /// The part of the entitlement left unpaid.
    pub fn shortfall(&self) -> Decimal {
        self.entitlement - self.paid
    }
}

/// The result of distributing an amount among claims.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Distribution<K> {
    /// The amount that was available.
    pub available: Decimal,
    /// One payment per claim, in the order the claims were given (for
    /// [`by_class`], class by class).
    pub payments: Vec<Payment<K>>,
    /// What was left after every claim was paid in full: passes to the next
    /// stage. Zero unless every claim was paid in full.
    pub residual: Decimal,
}

impl<K> Distribution<K> {
    /// The total paid out.
    pub fn total_paid(&self) -> Decimal {
        self.payments.iter().map(|p| p.paid).sum()
    }
}

/// Why a distribution could not be made.
#[derive(Debug, Clone, PartialEq, Eq, Error)]
pub enum DistributionError {
    /// The amount available was negative.
    #[error("the amount available is negative: {0}")]
    NegativeAvailable(Decimal),
    /// An entitlement was negative.
    #[error("an entitlement is negative: {0}")]
    NegativeEntitlement(Decimal),
    /// An amount was finer than the minor unit of the currency.
    #[error("{amount} is not a whole number of minor units at scale {scale}")]
    NotWholeMinorUnits {
        /// The amount.
        amount: Decimal,
        /// The scale it was checked against.
        scale: u32,
    },
    /// The scale was above [`MAX_SCALE`].
    #[error("scale {0} is above the maximum of {MAX_SCALE}")]
    ScaleTooLarge(u32),
    /// Two claims in one call had the same key.
    #[error("two claims have the same key")]
    DuplicateKey,
    /// The amounts were too large to divide exactly (above about 2^64 minor
    /// units each).
    #[error("the amounts are too large to distribute exactly")]
    Overflow,
}

/// Limits an entitlement to `limit`, when there is one. A negative limit
/// limits it to zero.
pub fn cap(entitlement: Decimal, limit: Option<Decimal>) -> Decimal {
    match limit {
        Some(limit) if limit < entitlement => limit.max(Decimal::ZERO),
        _ => entitlement,
    }
}

/// Pays `claims` strictly in the order given: each is paid in full before
/// the next receives anything.
pub fn sequential<K: Ord + Clone>(
    available: Decimal,
    claims: &[Claim<K>],
    scale: u32,
) -> Result<Distribution<K>, DistributionError> {
    let classes: Vec<Vec<Claim<K>>> = claims.iter().map(|c| vec![c.clone()]).collect();
    by_class(available, &classes, scale)
}

/// Shares `available` among `claims` of equal rank, in proportion to their
/// entitlements, paying nobody more than their entitlement.
pub fn pro_rata<K: Ord + Clone>(
    available: Decimal,
    claims: &[Claim<K>],
    scale: u32,
) -> Result<Distribution<K>, DistributionError> {
    by_class(available, &[claims.to_vec()], scale)
}

/// Pays ranking `classes` in order, pro-rata within each class: no claim in
/// a class receives anything until every claim in the classes before it is
/// paid in full. Keys must be unique across all classes.
pub fn by_class<K: Ord + Clone>(
    available: Decimal,
    classes: &[Vec<Claim<K>>],
    scale: u32,
) -> Result<Distribution<K>, DistributionError> {
    if scale > MAX_SCALE {
        return Err(DistributionError::ScaleTooLarge(scale));
    }
    if available.is_sign_negative() && !available.is_zero() {
        return Err(DistributionError::NegativeAvailable(available));
    }
    let mut keys = BTreeSet::new();
    for claim in classes.iter().flatten() {
        if claim.entitlement.is_sign_negative() && !claim.entitlement.is_zero() {
            return Err(DistributionError::NegativeEntitlement(claim.entitlement));
        }
        if !keys.insert(&claim.key) {
            return Err(DistributionError::DuplicateKey);
        }
    }

    let mut left = to_units(available, scale)?;
    let mut payments = Vec::with_capacity(keys.len());
    for class in classes {
        let entitlements = class
            .iter()
            .map(|c| to_units(c.entitlement, scale))
            .collect::<Result<Vec<_>, _>>()?;
        let tie_rank = tie_ranks(class);
        let mut paid = vec![0u128; class.len()];
        left = units::pro_rata(left, &entitlements, &tie_rank, &mut paid)
            .map_err(|units::Overflow| DistributionError::Overflow)?;
        for (claim, units) in class.iter().zip(paid) {
            payments.push(Payment {
                key: claim.key.clone(),
                entitlement: claim.entitlement,
                paid: from_units(units, scale)?,
            });
        }
    }
    Ok(Distribution {
        available,
        payments,
        residual: from_units(left, scale)?,
    })
}

/// Each claim's position in key order, for breaking rounding ties.
fn tie_ranks<K: Ord>(class: &[Claim<K>]) -> Vec<usize> {
    let mut order: Vec<usize> = (0..class.len()).collect();
    order.sort_by(|&a, &b| class[a].key.cmp(&class[b].key));
    let mut rank = vec![0; class.len()];
    for (position, index) in order.into_iter().enumerate() {
        rank[index] = position;
    }
    rank
}

/// `10^scale`, for `scale <= MAX_SCALE`.
fn unit_factor(scale: u32) -> Decimal {
    Decimal::from(10u64.pow(scale))
}

/// Converts a non-negative amount to whole minor units.
fn to_units(amount: Decimal, scale: u32) -> Result<u128, DistributionError> {
    let scaled = amount
        .checked_mul(unit_factor(scale))
        .ok_or(DistributionError::Overflow)?;
    if !scaled.fract().is_zero() {
        return Err(DistributionError::NotWholeMinorUnits { amount, scale });
    }
    scaled.to_u128().ok_or(DistributionError::Overflow)
}

/// Converts whole minor units back to an amount at `scale`.
fn from_units(units: u128, scale: u32) -> Result<Decimal, DistributionError> {
    let mantissa = i128::try_from(units).map_err(|_| DistributionError::Overflow)?;
    Decimal::try_from_i128_with_scale(mantissa, scale).map_err(|_| DistributionError::Overflow)
}

#[cfg(test)]
mod tests {
    use super::*;
    use rust_decimal_macros::dec;

    #[test]
    fn sequential_pays_in_order() {
        let claims = [Claim::new("a", dec!(60)), Claim::new("b", dec!(25))];
        let d = sequential(dec!(65), &claims, 2).unwrap();
        assert_eq!(d.payments[0].paid, dec!(60));
        assert_eq!(d.payments[1].paid, dec!(5));
        assert_eq!(d.payments[1].shortfall(), dec!(20));
        assert_eq!(d.residual, dec!(0));
    }

    #[test]
    fn surplus_is_residual() {
        let claims = [Claim::new("a", dec!(10)), Claim::new("b", dec!(20))];
        let d = pro_rata(dec!(35.50), &claims, 2).unwrap();
        assert_eq!(d.total_paid(), dec!(30));
        assert_eq!(d.residual, dec!(5.50));
    }

    #[test]
    fn pro_rata_rounds_by_largest_remainder() {
        // 100.00 three ways: 33.34 / 33.33 / 33.33, the extra cent to the
        // smallest key because the remainders tie.
        let claims = [
            Claim::new("c", dec!(50)),
            Claim::new("a", dec!(50)),
            Claim::new("b", dec!(50)),
        ];
        let d = pro_rata(dec!(100), &claims, 2).unwrap();
        let paid: Vec<_> = d.payments.iter().map(|p| (p.key, p.paid)).collect();
        assert_eq!(
            paid,
            vec![("c", dec!(33.33)), ("a", dec!(33.34)), ("b", dec!(33.33))]
        );
        assert_eq!(d.residual, dec!(0));
    }

    #[test]
    fn by_class_is_sequential_between_classes() {
        let classes = vec![
            vec![Claim::new(1, dec!(10))],
            vec![Claim::new(2, dec!(30)), Claim::new(3, dec!(10))],
            vec![Claim::new(4, dec!(5))],
        ];
        let d = by_class(dec!(30), &classes, 0).unwrap();
        let paid: Vec<_> = d.payments.iter().map(|p| p.paid).collect();
        assert_eq!(paid, vec![dec!(10), dec!(15), dec!(5), dec!(0)]);
    }

    #[test]
    fn caps() {
        assert_eq!(cap(dec!(100), None), dec!(100));
        assert_eq!(cap(dec!(100), Some(dec!(40))), dec!(40));
        assert_eq!(cap(dec!(100), Some(dec!(140))), dec!(100));
        assert_eq!(cap(dec!(100), Some(dec!(-1))), dec!(0));
        let c = Claim::capped("x", dec!(100), Some(dec!(40)));
        assert_eq!(c.entitlement, dec!(40));
    }

    #[test]
    fn rejects_bad_input() {
        let ok = [Claim::new("a", dec!(1))];
        assert_eq!(
            pro_rata(dec!(-1), &ok, 2),
            Err(DistributionError::NegativeAvailable(dec!(-1)))
        );
        assert_eq!(
            pro_rata(dec!(1), &[Claim::new("a", dec!(-2))], 2),
            Err(DistributionError::NegativeEntitlement(dec!(-2)))
        );
        assert_eq!(
            pro_rata(dec!(1.005), &ok, 2),
            Err(DistributionError::NotWholeMinorUnits {
                amount: dec!(1.005),
                scale: 2
            })
        );
        assert_eq!(
            pro_rata(
                dec!(1),
                &[Claim::new("a", dec!(1)), Claim::new("a", dec!(2))],
                2
            ),
            Err(DistributionError::DuplicateKey)
        );
        assert_eq!(
            pro_rata(dec!(1), &ok, 19),
            Err(DistributionError::ScaleTooLarge(19))
        );
        let huge = Decimal::MAX;
        assert_eq!(pro_rata(huge, &ok, 2), Err(DistributionError::Overflow));
    }

    #[test]
    fn empty_and_zero() {
        let none: [Claim<u8>; 0] = [];
        let d = pro_rata(dec!(12.34), &none, 2).unwrap();
        assert_eq!(d.residual, dec!(12.34));
        let zeros = [Claim::new(1, dec!(0)), Claim::new(2, dec!(0))];
        let d = pro_rata(dec!(0), &zeros, 2).unwrap();
        assert_eq!(d.total_paid(), dec!(0));
        assert_eq!(d.residual, dec!(0));
    }
}
