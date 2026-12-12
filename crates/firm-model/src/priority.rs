//! Priority resolution: from priority arrangements to ordered ranking
//! classes (#26, #1 §2.A, §3).
//!
//! Seniority is not a property of a loan. It is a relationship between two
//! claims that holds in a context: a debtor's estate, a pool of assets, a
//! jurisdiction, a period. Two creditors can rank equally in general and
//! one ahead of the other over the proceeds of one asset. The `.mox` model
//! stores those relationships as `PriorityArrangement` records
//! (`model/priority/priority.mox`); this module answers the question the
//! engine asks of them: *for this distribution, in what order do these
//! claims rank?*
//!
//! # Resolution
//!
//! [`resolve`] takes the claims to rank, the arrangements and a [`Query`]
//! (debtor, asset being distributed, jurisdiction, date) and returns
//! [`Ranking`] classes from first to last. Claims in the same class rank
//! equally (pari passu).
//!
//! 1. **Applicability.** An arrangement applies when every context field it
//!    sets matches the query: the debtor, the jurisdiction, the effective
//!    period (both ends inclusive), and the asset pool. An arrangement with
//!    an empty pool applies to every distribution from the debtor's estate;
//!    one with a pool applies only to the distribution of an asset in it.
//! 2. **Specificity.** When several applicable arrangements relate the same
//!    two claims, the most specific wins: an arrangement over a named asset
//!    pool beats one without, then one naming the debtor beats one without,
//!    then one naming the jurisdiction. This is what lets a general pari
//!    passu arrangement give way to a priority over one asset. Equally
//!    specific arrangements that disagree are a [`Conflict::Contradictory`].
//! 3. **Ordering.** Equal-ranking claims are merged into classes; the
//!    "ranks ahead" and "subordinated" relations order the classes. A
//!    claim that must rank both ahead of and equal to another, or a cycle,
//!    is a [`Conflict::Inconsistent`].
//! 4. **Layering.** Each class takes the earliest position its relations
//!    allow (longest path from a class that nothing ranks ahead of), and
//!    classes at the same position are merged. A claim that no arrangement
//!    relates to the others therefore ranks in the first class: the pari
//!    passu default, as far as the arrangements allow it.
//!
//! Only the claims passed in are ranked. An arrangement naming a claim
//! that is not in the list is ignored, and orderings are not inferred
//! through claims outside the list.
//!
//! [`Relation::Subordinated`] orders claims exactly like
//! [`Relation::RanksAhead`]. The distinction is kept for the engine:
//! contractual subordination binds only the parties to it (turnover), while
//! a ranking binds every creditor in the estate.
//!
//! Everything is deterministic: ordered maps and sets throughout, so the
//! same inputs give the same ranking whatever order they are listed in.

use std::collections::{BTreeMap, BTreeSet};

use chrono::NaiveDate;

/// How the senior claim of an arrangement relates to the junior one.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum Relation {
    /// The senior claim is paid in full before the junior claim receives
    /// anything (a first-ranking against a second-ranking mortgage).
    RanksAhead,
    /// The two claims share rateably (pari passu). Senior and junior are
    /// interchangeable.
    RanksEqual,
    /// The junior claim is contractually subordinated to the senior one.
    Subordinated,
}

impl Relation {
    /// The code the generated API stores and returns (the `.mox` literal).
    pub const fn code(self) -> &'static str {
        match self {
            Relation::RanksAhead => "RANKS_AHEAD",
            Relation::RanksEqual => "RANKS_EQUAL",
            Relation::Subordinated => "SUBORDINATED",
        }
    }
}

/// Where and when an arrangement holds. Every field left unset matches any
/// query.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Context<K> {
    /// The debtor whose estate the ranking applies in.
    pub debtor: Option<K>,
    /// The assets whose proceeds the ranking applies to. Empty means every
    /// distribution from the debtor's estate.
    pub pool: BTreeSet<K>,
    /// ISO 3166-1 code of the jurisdiction the ranking applies in.
    pub jurisdiction: Option<String>,
    /// First day the arrangement applies.
    pub effective_from: Option<NaiveDate>,
    /// Last day the arrangement applies.
    pub effective_to: Option<NaiveDate>,
}

impl<K> Default for Context<K> {
    fn default() -> Self {
        Context {
            debtor: None,
            pool: BTreeSet::new(),
            jurisdiction: None,
            effective_from: None,
            effective_to: None,
        }
    }
}

impl<K: Ord> Context<K> {
    fn applies_to(&self, query: &Query<K>) -> bool {
        let debtor = self.debtor.as_ref().is_none_or(|d| *d == query.debtor);
        let pool = self.pool.is_empty()
            || query
                .asset
                .as_ref()
                .is_some_and(|asset| self.pool.contains(asset));
        let jurisdiction = match (&self.jurisdiction, &query.jurisdiction) {
            (None, _) => true,
            (Some(own), Some(asked)) => own == asked,
            (Some(_), None) => false,
        };
        let period = query.as_of.is_none_or(|day| {
            self.effective_from.is_none_or(|from| from <= day)
                && self.effective_to.is_none_or(|to| day <= to)
        });
        debtor && pool && jurisdiction && period
    }

    /// Pool beats debtor beats jurisdiction (lexicographic).
    fn specificity(&self) -> (bool, bool, bool) {
        (
            !self.pool.is_empty(),
            self.debtor.is_some(),
            self.jurisdiction.is_some(),
        )
    }

    fn same_scope(&self, other: &Self) -> bool {
        self.debtor == other.debtor
            && self.pool == other.pool
            && self.jurisdiction == other.jurisdiction
    }

    fn overlaps_in_time(&self, other: &Self) -> bool {
        let starts_before_other_ends = match (self.effective_from, other.effective_to) {
            (Some(from), Some(to)) => from <= to,
            _ => true,
        };
        let other_starts_before_self_ends = match (other.effective_from, self.effective_to) {
            (Some(from), Some(to)) => from <= to,
            _ => true,
        };
        starts_before_other_ends && other_starts_before_self_ends
    }
}

/// One priority arrangement between two claims.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Arrangement<K> {
    /// Identifies the arrangement in conflicts and in [`Ranking::applied`].
    pub id: K,
    /// The senior claim.
    pub senior: K,
    /// The junior claim.
    pub junior: K,
    /// How the senior claim relates to the junior one.
    pub relation: Relation,
    /// Where and when it holds.
    pub context: Context<K>,
}

/// The distribution a ranking is asked for.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Query<K> {
    /// The debtor whose estate is being distributed.
    pub debtor: K,
    /// The asset whose proceeds are being distributed, or `None` for the
    /// general (unsecured) distribution of the estate.
    pub asset: Option<K>,
    /// ISO 3166-1 code of the jurisdiction of the proceedings.
    pub jurisdiction: Option<String>,
    /// The date of the distribution; `None` ignores effective periods.
    pub as_of: Option<NaiveDate>,
}

/// Ranking classes, first to last.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Ranking<K: Ord> {
    /// Classes from first-ranking to last. Claims within a class rank
    /// equally.
    pub classes: Vec<BTreeSet<K>>,
    /// The arrangements that decided the ranking (the most specific
    /// applicable one for each related pair), for the explanation trace.
    pub applied: BTreeSet<K>,
}

impl<K: Ord> Ranking<K> {
    /// The position (0 = first) of a claim's class, if the claim was ranked.
    pub fn position(&self, claim: &K) -> Option<usize> {
        self.classes.iter().position(|class| class.contains(claim))
    }
}

/// Why arrangements cannot be resolved.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Conflict<K: Ord> {
    /// An arrangement relates a claim to itself.
    SelfReference {
        /// The arrangement.
        arrangement: K,
    },
    /// Equally specific arrangements that apply together disagree about
    /// how two claims rank.
    Contradictory {
        /// The two claims, in order.
        claims: (K, K),
        /// The disagreeing arrangements.
        arrangements: BTreeSet<K>,
    },
    /// The relations cannot all hold: a cycle, or a claim that must rank
    /// both ahead of and equal to another.
    Inconsistent {
        /// The claims involved.
        claims: BTreeSet<K>,
        /// The arrangements that relate them.
        arrangements: BTreeSet<K>,
    },
}

/// A decided relation between two claims, normalised.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord)]
enum Edge<K> {
    /// `.0` ranks ahead of `.1`.
    Ahead(K, K),
    /// The two rank equally; stored in order.
    Equal(K, K),
}

impl<K: Ord + Clone> Arrangement<K> {
    fn edge(&self) -> Edge<K> {
        match self.relation {
            Relation::RanksAhead | Relation::Subordinated => {
                Edge::Ahead(self.senior.clone(), self.junior.clone())
            }
            Relation::RanksEqual => {
                let (a, b) = ordered(self.senior.clone(), self.junior.clone());
                Edge::Equal(a, b)
            }
        }
    }

    fn pair(&self) -> (K, K) {
        ordered(self.senior.clone(), self.junior.clone())
    }
}

fn ordered<K: Ord>(a: K, b: K) -> (K, K) {
    if a <= b {
        (a, b)
    } else {
        (b, a)
    }
}

/// Rank `claims` for the distribution described by `query`.
///
/// Returns every conflict found, not only the first, so that validation
/// can report them all.
pub fn resolve<K: Ord + Clone>(
    claims: &[K],
    arrangements: &[Arrangement<K>],
    query: &Query<K>,
) -> Result<Ranking<K>, Vec<Conflict<K>>> {
    let claims: BTreeSet<K> = claims.iter().cloned().collect();
    let mut conflicts = Vec::new();

    // 1–2. Applicable arrangements per pair; keep the most specific.
    let mut by_pair: BTreeMap<(K, K), Vec<&Arrangement<K>>> = BTreeMap::new();
    for arrangement in arrangements {
        if arrangement.senior == arrangement.junior {
            if claims.contains(&arrangement.senior) && arrangement.context.applies_to(query) {
                conflicts.push(Conflict::SelfReference {
                    arrangement: arrangement.id.clone(),
                });
            }
            continue;
        }
        if claims.contains(&arrangement.senior)
            && claims.contains(&arrangement.junior)
            && arrangement.context.applies_to(query)
        {
            by_pair
                .entry(arrangement.pair())
                .or_default()
                .push(arrangement);
        }
    }

    let mut edges: BTreeMap<Edge<K>, BTreeSet<K>> = BTreeMap::new();
    let mut applied = BTreeSet::new();
    for (pair, candidates) in by_pair {
        let best = candidates
            .iter()
            .map(|a| a.context.specificity())
            .max()
            .expect("a pair is only recorded with a candidate");
        let winners: Vec<&&Arrangement<K>> = candidates
            .iter()
            .filter(|a| a.context.specificity() == best)
            .collect();
        let decided: BTreeSet<Edge<K>> = winners.iter().map(|a| a.edge()).collect();
        let ids: BTreeSet<K> = winners.iter().map(|a| a.id.clone()).collect();
        if decided.len() > 1 {
            conflicts.push(Conflict::Contradictory {
                claims: pair,
                arrangements: ids,
            });
            continue;
        }
        let edge = decided.into_iter().next().expect("one decided edge");
        applied.extend(ids.iter().cloned());
        edges.entry(edge).or_default().extend(ids);
    }

    // 3. Merge equal-ranking claims into classes (union-find over ordered
    //    maps; the representative is the smallest member).
    let mut parent: BTreeMap<K, K> = claims.iter().map(|c| (c.clone(), c.clone())).collect();
    let mut equal_ids: BTreeMap<K, BTreeSet<K>> = BTreeMap::new();
    for (edge, ids) in &edges {
        if let Edge::Equal(a, b) = edge {
            let (ra, rb) = (find(&parent, a), find(&parent, b));
            let (keep, drop) = ordered(ra, rb);
            parent.insert(drop, keep.clone());
            equal_ids
                .entry(keep)
                .or_default()
                .extend(ids.iter().cloned());
        }
    }
    let class_of: BTreeMap<K, K> = claims
        .iter()
        .map(|c| (c.clone(), find(&parent, c)))
        .collect();
    let mut members: BTreeMap<K, BTreeSet<K>> = BTreeMap::new();
    for (claim, root) in &class_of {
        members
            .entry(root.clone())
            .or_default()
            .insert(claim.clone());
    }
    // Arrangement ids that made each class, gathered by final root.
    let mut class_ids: BTreeMap<K, BTreeSet<K>> = BTreeMap::new();
    for (root, ids) in equal_ids {
        class_ids
            .entry(find(&parent, &root))
            .or_default()
            .extend(ids);
    }

    // Order between classes.
    let mut successors: BTreeMap<K, BTreeSet<K>> = members
        .keys()
        .map(|r| (r.clone(), BTreeSet::new()))
        .collect();
    let mut edge_ids: BTreeMap<(K, K), BTreeSet<K>> = BTreeMap::new();
    for (edge, ids) in &edges {
        if let Edge::Ahead(senior, junior) = edge {
            let (rs, rj) = (class_of[senior].clone(), class_of[junior].clone());
            if rs == rj {
                let mut involved = ids.clone();
                involved.extend(class_ids.get(&rs).into_iter().flatten().cloned());
                conflicts.push(Conflict::Inconsistent {
                    claims: members[&rs].clone(),
                    arrangements: involved,
                });
                continue;
            }
            successors.entry(rs.clone()).or_default().insert(rj.clone());
            edge_ids
                .entry((rs, rj))
                .or_default()
                .extend(ids.iter().cloned());
        }
    }

    // 4. Longest-path layering (Kahn's algorithm in key order). Classes
    //    left over are on or behind a cycle.
    let mut indegree: BTreeMap<K, usize> = members.keys().map(|r| (r.clone(), 0)).collect();
    for targets in successors.values() {
        for target in targets {
            *indegree.get_mut(target).expect("known class") += 1;
        }
    }
    let mut layer: BTreeMap<K, usize> = BTreeMap::new();
    let mut ready: BTreeSet<K> = indegree
        .iter()
        .filter(|(_, d)| **d == 0)
        .map(|(r, _)| r.clone())
        .collect();
    for root in &ready {
        layer.insert(root.clone(), 0);
    }
    while let Some(root) = ready.pop_first() {
        let depth = layer[&root];
        for next in &successors[&root] {
            let entry = layer.entry(next.clone()).or_insert(0);
            *entry = (*entry).max(depth + 1);
            let d = indegree.get_mut(next).expect("known class");
            *d -= 1;
            if *d == 0 {
                ready.insert(next.clone());
            }
        }
    }
    let stuck: BTreeSet<K> = indegree
        .iter()
        .filter(|(_, d)| **d > 0)
        .map(|(r, _)| r.clone())
        .collect();
    if !stuck.is_empty() {
        let claims: BTreeSet<K> = stuck
            .iter()
            .flat_map(|r| members[r].iter().cloned())
            .collect();
        let arrangements: BTreeSet<K> = edge_ids
            .iter()
            .filter(|((s, j), _)| stuck.contains(s) && stuck.contains(j))
            .flat_map(|(_, ids)| ids.iter().cloned())
            .collect();
        conflicts.push(Conflict::Inconsistent {
            claims,
            arrangements,
        });
    }

    if !conflicts.is_empty() {
        return Err(conflicts);
    }

    let depth = layer.values().copied().max().map_or(0, |d| d + 1);
    let mut classes: Vec<BTreeSet<K>> = vec![BTreeSet::new(); depth];
    for (root, position) in layer {
        classes[position].extend(members[&root].iter().cloned());
    }
    Ok(Ranking { classes, applied })
}

fn find<K: Ord + Clone>(parent: &BTreeMap<K, K>, key: &K) -> K {
    let mut current = key.clone();
    loop {
        let next = &parent[&current];
        if *next == current {
            return current;
        }
        current = next.clone();
    }
}

/// Conflicts visible without a query: arrangements that relate a claim to
/// itself, and arrangements with the same scope (debtor, pool,
/// jurisdiction) and overlapping effective periods that disagree about the
/// same two claims. These feed structural validation (#29); cycles across
/// several arrangements are found by [`resolve`] for the distribution in
/// which they bite.
pub fn find_conflicts<K: Ord + Clone>(arrangements: &[Arrangement<K>]) -> Vec<Conflict<K>> {
    let mut conflicts = Vec::new();
    let mut by_pair: BTreeMap<(K, K), Vec<&Arrangement<K>>> = BTreeMap::new();
    for arrangement in arrangements {
        if arrangement.senior == arrangement.junior {
            conflicts.push(Conflict::SelfReference {
                arrangement: arrangement.id.clone(),
            });
        } else {
            by_pair
                .entry(arrangement.pair())
                .or_default()
                .push(arrangement);
        }
    }
    let mut seen: BTreeSet<((K, K), BTreeSet<K>)> = BTreeSet::new();
    for (pair, group) in by_pair {
        for (i, a) in group.iter().enumerate() {
            for b in &group[i + 1..] {
                if a.context.same_scope(&b.context)
                    && a.context.overlaps_in_time(&b.context)
                    && a.edge() != b.edge()
                {
                    let ids: BTreeSet<K> = [a.id.clone(), b.id.clone()].into();
                    if seen.insert((pair.clone(), ids.clone())) {
                        conflicts.push(Conflict::Contradictory {
                            claims: pair.clone(),
                            arrangements: ids,
                        });
                    }
                }
            }
        }
    }
    conflicts
}

#[cfg(test)]
mod tests {
    use super::*;

    fn day(y: i32, m: u32, d: u32) -> NaiveDate {
        NaiveDate::from_ymd_opt(y, m, d).expect("valid date")
    }

    fn arrangement(
        id: &'static str,
        senior: &'static str,
        junior: &'static str,
        relation: Relation,
        context: Context<&'static str>,
    ) -> Arrangement<&'static str> {
        Arrangement {
            id,
            senior,
            junior,
            relation,
            context,
        }
    }

    fn general(debtor: &'static str) -> Context<&'static str> {
        Context {
            debtor: Some(debtor),
            ..Context::default()
        }
    }

    fn over(debtor: &'static str, assets: &[&'static str]) -> Context<&'static str> {
        Context {
            debtor: Some(debtor),
            pool: assets.iter().copied().collect(),
            ..Context::default()
        }
    }

    fn query(asset: Option<&'static str>) -> Query<&'static str> {
        Query {
            debtor: "co",
            asset,
            jurisdiction: Some("NZ".into()),
            as_of: Some(day(2026, 12, 31)),
        }
    }

    fn classes(ranking: &Ranking<&'static str>) -> Vec<Vec<&'static str>> {
        ranking
            .classes
            .iter()
            .map(|c| c.iter().copied().collect())
            .collect()
    }

    /// #1 §2.A: two creditors rank pari passu generally, but one is
    /// prioritised over a specific asset.
    #[test]
    fn pari_passu_generally_but_prioritised_over_one_asset() {
        let arrangements = [
            arrangement("pp", "a", "b", Relation::RanksEqual, general("co")),
            arrangement(
                "first",
                "a",
                "b",
                Relation::RanksAhead,
                over("co", &["property"]),
            ),
        ];
        let over_property = resolve(&["a", "b"], &arrangements, &query(Some("property")))
            .expect("resolves over the property");
        assert_eq!(classes(&over_property), [["a"], ["b"]]);
        assert_eq!(over_property.applied, ["first"].into());

        let over_equipment = resolve(&["a", "b"], &arrangements, &query(Some("equipment")))
            .expect("resolves over other assets");
        assert_eq!(classes(&over_equipment), [["a", "b"]]);

        let general = resolve(&["a", "b"], &arrangements, &query(None))
            .expect("resolves for the general distribution");
        assert_eq!(classes(&general), [["a", "b"]]);
        assert_eq!(general.applied, ["pp"].into());
    }

    #[test]
    fn subordination_orders_like_ranking_ahead() {
        let arrangements = [
            arrangement("s1", "senior", "mezz", Relation::RanksAhead, general("co")),
            arrangement("s2", "mezz", "sub", Relation::Subordinated, general("co")),
        ];
        let ranking =
            resolve(&["sub", "mezz", "senior"], &arrangements, &query(None)).expect("resolves");
        assert_eq!(classes(&ranking), [["senior"], ["mezz"], ["sub"]]);
        assert_eq!(ranking.position(&"sub"), Some(2));
    }

    #[test]
    fn unrelated_claims_rank_in_the_first_class() {
        let arrangements = [arrangement(
            "x",
            "a",
            "b",
            Relation::RanksAhead,
            general("co"),
        )];
        let ranking = resolve(&["a", "b", "c"], &arrangements, &query(None)).expect("resolves");
        assert_eq!(classes(&ranking), [vec!["a", "c"], vec!["b"]]);
    }

    #[test]
    fn equally_specific_disagreement_is_contradictory() {
        let arrangements = [
            arrangement("x", "a", "b", Relation::RanksAhead, general("co")),
            arrangement("y", "b", "a", Relation::RanksAhead, general("co")),
        ];
        let conflicts = resolve(&["a", "b"], &arrangements, &query(None)).expect_err("conflict");
        assert_eq!(
            conflicts,
            [Conflict::Contradictory {
                claims: ("a", "b"),
                arrangements: ["x", "y"].into(),
            }]
        );
    }

    #[test]
    fn a_cycle_is_inconsistent() {
        let arrangements = [
            arrangement("ab", "a", "b", Relation::RanksAhead, general("co")),
            arrangement("bc", "b", "c", Relation::RanksAhead, general("co")),
            arrangement("ca", "c", "a", Relation::RanksAhead, general("co")),
        ];
        let conflicts =
            resolve(&["a", "b", "c"], &arrangements, &query(None)).expect_err("conflict");
        assert_eq!(
            conflicts,
            [Conflict::Inconsistent {
                claims: ["a", "b", "c"].into(),
                arrangements: ["ab", "bc", "ca"].into(),
            }]
        );
    }

    #[test]
    fn ahead_within_an_equal_class_is_inconsistent() {
        let arrangements = [
            arrangement("ab", "a", "b", Relation::RanksEqual, general("co")),
            arrangement("bc", "b", "c", Relation::RanksEqual, general("co")),
            arrangement("ac", "a", "c", Relation::RanksAhead, general("co")),
        ];
        let conflicts =
            resolve(&["a", "b", "c"], &arrangements, &query(None)).expect_err("conflict");
        assert_eq!(
            conflicts,
            [Conflict::Inconsistent {
                claims: ["a", "b", "c"].into(),
                arrangements: ["ab", "ac", "bc"].into(),
            }]
        );
    }

    #[test]
    fn effective_periods_and_jurisdiction_limit_applicability() {
        let expired = Context {
            effective_to: Some(day(2025, 12, 31)),
            ..general("co")
        };
        let australian = Context {
            jurisdiction: Some("AU".into()),
            ..general("co")
        };
        let other_debtor = general("parent");
        let arrangements = [
            arrangement("old", "a", "b", Relation::RanksAhead, expired),
            arrangement("au", "b", "a", Relation::RanksAhead, australian),
            arrangement("parent", "a", "b", Relation::RanksAhead, other_debtor),
        ];
        let ranking = resolve(&["a", "b"], &arrangements, &query(None)).expect("resolves");
        assert_eq!(classes(&ranking), [["a", "b"]]);
        assert!(ranking.applied.is_empty());
    }

    #[test]
    fn claims_outside_the_list_are_ignored() {
        let arrangements = [
            arrangement("ax", "a", "x", Relation::RanksAhead, general("co")),
            arrangement("xb", "x", "b", Relation::RanksAhead, general("co")),
        ];
        let ranking = resolve(&["a", "b"], &arrangements, &query(None)).expect("resolves");
        assert_eq!(classes(&ranking), [["a", "b"]]);
    }

    #[test]
    fn find_conflicts_reports_self_reference_and_overlapping_contradictions() {
        let early = Context {
            effective_to: Some(day(2025, 12, 31)),
            ..general("co")
        };
        let late = Context {
            effective_from: Some(day(2026, 1, 1)),
            ..general("co")
        };
        let arrangements = [
            arrangement("self", "a", "a", Relation::RanksAhead, general("co")),
            // Same scope, overlapping: contradictory.
            arrangement("x", "a", "b", Relation::RanksAhead, general("co")),
            arrangement("y", "a", "b", Relation::RanksEqual, general("co")),
            // Same scope, disjoint periods: a change over time, not a conflict.
            arrangement("e", "c", "d", Relation::RanksAhead, early),
            arrangement("l", "d", "c", Relation::RanksAhead, late),
            // Different scope: specificity decides, not a conflict.
            arrangement(
                "p",
                "b",
                "a",
                Relation::RanksAhead,
                over("co", &["property"]),
            ),
        ];
        assert_eq!(
            find_conflicts(&arrangements),
            [
                Conflict::SelfReference {
                    arrangement: "self"
                },
                Conflict::Contradictory {
                    claims: ("a", "b"),
                    arrangements: ["x", "y"].into(),
                },
            ]
        );
    }
}
