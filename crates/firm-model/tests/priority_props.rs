//! Property tests for priority resolution (#26): any set of arrangements
//! consistent with some ranking resolves to a ranking that honours every
//! applied arrangement, and the result does not depend on listing order.

use firm_model::priority::{resolve, Arrangement, Context, Query, Relation};
use proptest::prelude::*;

/// A hidden ranking (a class index per claim) and arrangements drawn from
/// it, so they are always consistent with each other.
fn consistent_case() -> impl Strategy<Value = (Vec<u8>, Vec<Arrangement<u8>>)> {
    (2usize..8)
        .prop_flat_map(|n| {
            (
                proptest::collection::vec(0u8..4, n),
                proptest::collection::vec((0..n, 0..n, any::<bool>()), 0..12),
            )
        })
        .prop_map(|(class, picks)| {
            let mut arrangements = Vec::new();
            for (id, (i, j, subordinated)) in picks.into_iter().enumerate() {
                if i == j {
                    continue;
                }
                let (a, b) = (i as u8, j as u8);
                let relation = match class[i].cmp(&class[j]) {
                    std::cmp::Ordering::Equal => Relation::RanksEqual,
                    _ if subordinated => Relation::Subordinated,
                    _ => Relation::RanksAhead,
                };
                let (senior, junior) = if class[i] <= class[j] { (a, b) } else { (b, a) };
                arrangements.push(Arrangement {
                    id: 100 + id as u8,
                    senior,
                    junior,
                    relation,
                    context: Context {
                        debtor: Some(200),
                        ..Context::default()
                    },
                });
            }
            (class, arrangements)
        })
}

fn query() -> Query<u8> {
    Query {
        debtor: 200,
        asset: None,
        jurisdiction: None,
        as_of: None,
    }
}

proptest! {
    #[test]
    fn consistent_arrangements_resolve_and_are_honoured((class, arrangements) in consistent_case()) {
        let claims: Vec<u8> = (0..class.len() as u8).collect();
        let ranking = resolve(&claims, &arrangements, &query())
            .expect("arrangements drawn from one ranking never conflict");

        // Every claim is ranked exactly once.
        let ranked: usize = ranking.classes.iter().map(|c| c.len()).sum();
        prop_assert_eq!(ranked, claims.len());
        prop_assert!(ranking.classes.iter().all(|c| !c.is_empty()));

        for a in &arrangements {
            let (s, j) = (
                ranking.position(&a.senior).expect("ranked"),
                ranking.position(&a.junior).expect("ranked"),
            );
            match a.relation {
                Relation::RanksEqual => prop_assert_eq!(s, j),
                Relation::RanksAhead | Relation::Subordinated => prop_assert!(s < j),
            }
        }
    }

    #[test]
    fn listing_order_does_not_matter((class, arrangements) in consistent_case()) {
        let claims: Vec<u8> = (0..class.len() as u8).collect();
        let forward = resolve(&claims, &arrangements, &query()).expect("resolves");

        let mut reversed_claims = claims.clone();
        reversed_claims.reverse();
        let mut reversed_arrangements = arrangements.clone();
        reversed_arrangements.reverse();
        let backward = resolve(&reversed_claims, &reversed_arrangements, &query()).expect("resolves");

        prop_assert_eq!(forward, backward);
    }
}
