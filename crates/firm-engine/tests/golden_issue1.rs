//! Golden test: the asset-specific waterfall of #1 §4, reproduced with the
//! distribution primitives alone (the full pipeline is #34, #35).
//!
//! A commercial property sells for $700,000 with $50,000 of realisation
//! costs. Bank A ($600,000) holds first-ranking security over it, Bank B
//! ($250,000) second-ranking; Bank C ($300,000) is unsecured. There are no
//! other assets.
//!
//! | Creditor | Claim     | Recovery | Loss     |
//! |----------|-----------|----------|----------|
//! | Bank A   | 600,000   | 600,000  | 0        |
//! | Bank B   | 250,000   | 50,000   | 200,000  |
//! | Bank C   | 300,000   | 0        | 300,000  |

use firm_engine::{by_class, pro_rata, Claim};
use rust_decimal_macros::dec;

#[test]
fn issue_1_section_4() {
    let net_proceeds = dec!(700_000) - dec!(50_000);

    // The secured pool: one ranking class per security interest.
    let pool = by_class(
        net_proceeds,
        &[
            vec![Claim::new("Bank A", dec!(600_000))],
            vec![Claim::new("Bank B", dec!(250_000))],
        ],
        2,
    )
    .unwrap();
    assert_eq!(pool.payments[0].paid, dec!(600_000));
    assert_eq!(pool.payments[1].paid, dec!(50_000));
    assert_eq!(pool.residual, dec!(0));

    // The general estate: the pool's surplus, shared pari passu between
    // Bank B's deficiency claim and Bank C.
    let deficiency_b = pool.payments[1].shortfall();
    let estate = pro_rata(
        pool.residual,
        &[
            Claim::new("Bank B", deficiency_b),
            Claim::new("Bank C", dec!(300_000)),
        ],
        2,
    )
    .unwrap();

    let recovery = |key| {
        pool.payments
            .iter()
            .chain(&estate.payments)
            .filter(|p| p.key == key)
            .map(|p| p.paid)
            .sum::<rust_decimal::Decimal>()
    };
    assert_eq!(recovery("Bank A"), dec!(600_000));
    assert_eq!(recovery("Bank B"), dec!(50_000));
    assert_eq!(recovery("Bank C"), dec!(0));

    let claims = dec!(600_000) + dec!(250_000) + dec!(300_000);
    let recovered = recovery("Bank A") + recovery("Bank B") + recovery("Bank C");
    assert_eq!(recovered, dec!(650_000));
    assert_eq!(claims - recovered, dec!(500_000));
}
