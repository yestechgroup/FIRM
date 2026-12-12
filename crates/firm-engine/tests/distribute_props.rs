//! Property tests for the distribution primitives (ADR-007, #33). Each
//! property names the invariant it checks.

use firm_engine::{by_class, pro_rata, sequential, Claim, Distribution};
use proptest::prelude::*;
use rust_decimal::Decimal;

/// Cents up to about 10^13 dollars: large enough to exercise big amounts,
/// small enough that products stay exact.
fn cents() -> impl Strategy<Value = i64> {
    prop_oneof![0i64..1_000, 0i64..1_000_000_000_000_000]
}

fn amount(c: i64) -> Decimal {
    Decimal::new(c, 2)
}

fn claims() -> impl Strategy<Value = Vec<Claim<u32>>> {
    prop::collection::vec(cents(), 0..8).prop_map(|cs| {
        cs.into_iter()
            .enumerate()
            .map(|(i, c)| Claim::new(i as u32, amount(c)))
            .collect()
    })
}

fn classes() -> impl Strategy<Value = Vec<Vec<Claim<u32>>>> {
    prop::collection::vec(prop::collection::vec(cents(), 0..4), 0..5).prop_map(|classes| {
        let mut key = 0u32;
        classes
            .into_iter()
            .map(|class| {
                class
                    .into_iter()
                    .map(|c| {
                        key += 1;
                        Claim::new(key, amount(c))
                    })
                    .collect()
            })
            .collect()
    })
}

/// INV-001, INV-002, INV-003, INV-006, and the residual rule.
fn check_common(d: &Distribution<u32>) {
    // INV-001 conservation.
    assert_eq!(d.total_paid() + d.residual, d.available);
    // INV-002 never more than available.
    assert!(d.total_paid() <= d.available);
    for p in &d.payments {
        // INV-006 non-negative.
        assert!(p.paid >= Decimal::ZERO);
        // INV-003 entitlement cap.
        assert!(p.paid <= p.entitlement);
    }
    // Residual only once every claim is paid in full.
    if d.residual > Decimal::ZERO {
        assert!(d.payments.iter().all(|p| p.paid == p.entitlement));
    }
}

proptest! {
    #[test]
    fn sequential_respects_order(available in cents(), claims in claims()) {
        let d = sequential(amount(available), &claims, 2).unwrap();
        check_common(&d);
        // INV-004 priority.
        let first_short = d.payments.iter().position(|p| p.paid < p.entitlement);
        if let Some(i) = first_short {
            prop_assert!(d.payments[i + 1..].iter().all(|p| p.paid.is_zero()));
        }
    }

    #[test]
    fn pro_rata_is_within_one_unit(available in cents(), claims in claims()) {
        let d = pro_rata(amount(available), &claims, 2).unwrap();
        check_common(&d);
        // INV-005 quota: within one cent of the exact share.
        let total: Decimal = claims.iter().map(|c| c.entitlement).sum();
        if d.available < total {
            for p in &d.payments {
                let exact = d.available * p.entitlement / total;
                prop_assert!((p.paid - exact).abs() < Decimal::new(1, 2));
            }
        }
    }

    #[test]
    fn by_class_respects_ranking(available in cents(), classes in classes()) {
        let d = by_class(amount(available), &classes, 2).unwrap();
        check_common(&d);
        // INV-004 priority between classes.
        let mut offset = 0;
        let mut short = false;
        for class in &classes {
            let payments = &d.payments[offset..offset + class.len()];
            if short {
                prop_assert!(payments.iter().all(|p| p.paid.is_zero()));
            }
            short |= payments.iter().any(|p| p.paid < p.entitlement);
            offset += class.len();
        }
    }

    /// INV-007 determinism, including independence from listing order.
    #[test]
    fn pro_rata_ignores_listing_order(available in cents(), claims in claims()) {
        let a = pro_rata(amount(available), &claims, 2).unwrap();
        let b = pro_rata(amount(available), &claims, 2).unwrap();
        prop_assert_eq!(&a, &b);
        let mut reversed = claims.clone();
        reversed.reverse();
        let r = pro_rata(amount(available), &reversed, 2).unwrap();
        let mut fwd: Vec<_> = a.payments.iter().map(|p| (p.key, p.paid)).collect();
        let mut rev: Vec<_> = r.payments.iter().map(|p| (p.key, p.paid)).collect();
        fwd.sort();
        rev.sort();
        prop_assert_eq!(fwd, rev);
    }

    /// INV-012 monotonicity: more available never pays anyone less, except
    /// by the one minor unit pro-rata rounding can move.
    #[test]
    fn more_available_never_pays_less(
        available in cents(),
        extra in 0i64..1_000_000,
        classes in classes(),
    ) {
        let low = by_class(amount(available), &classes, 2).unwrap();
        let high = by_class(amount(available + extra), &classes, 2).unwrap();
        for (l, h) in low.payments.iter().zip(&high.payments) {
            prop_assert!(h.paid + Decimal::new(1, 2) >= l.paid);
        }
    }
}
