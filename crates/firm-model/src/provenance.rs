//! Provenance: where each fact comes from, and so how far it can be relied
//! on (#28, #3 §6).
//!
//! Every stored record in the FIRM model carries a required
//! `provenance` (the [`ProvenanceKind`]) and optionally the source document,
//! who attested it and when (`provenanceSource`, `attestedBy`,
//! `provenanceDate` in the `.mox` model). The generated API rejects a record
//! without a provenance kind (HTTP 422), so a missing kind can only reach
//! this crate through hand-built input such as a JSON fixture; [`missing`]
//! catches that case.
//!
//! The bridge (#62) attaches a [`Provenance`] to every node and edge it
//! builds, keyed by the record it came from. [`ProvenanceSummary`] then
//! answers the question a result has to answer: which of its inputs are
//! assumptions, and which are verified, attested or third-party valuations.

use std::collections::{BTreeMap, BTreeSet};
use std::fmt;
use std::str::FromStr;

use chrono::NaiveDate;

/// How far a fact can be relied on. Attestation by an accountant is not
/// verification, and neither is a rating; FIRM keeps the four apart.
///
/// The order is from most to least reliable, so that the weakest input of a
/// result is its maximum.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum ProvenanceKind {
    /// Checked against an authoritative source (a register, a signed
    /// agreement, a bank statement).
    Verified,
    /// Attested by an accountant or another professional, but not
    /// independently verified.
    Attested,
    /// A valuation by a third-party valuer.
    Valuation,
    /// A model or management assumption.
    Assumption,
}

impl ProvenanceKind {
    /// All kinds, from most to least reliable.
    pub const ALL: [ProvenanceKind; 4] = [
        ProvenanceKind::Verified,
        ProvenanceKind::Attested,
        ProvenanceKind::Valuation,
        ProvenanceKind::Assumption,
    ];

    /// The code the generated API stores and returns (the `.mox` literal).
    pub const fn code(self) -> &'static str {
        match self {
            ProvenanceKind::Verified => "VERIFIED",
            ProvenanceKind::Attested => "ATTESTED",
            ProvenanceKind::Valuation => "VALUATION",
            ProvenanceKind::Assumption => "ASSUMPTION",
        }
    }
}

impl fmt::Display for ProvenanceKind {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(self.code())
    }
}

/// A provenance code that is not one of the four kinds.
#[derive(Debug, Clone, PartialEq, Eq, thiserror::Error)]
#[error("unknown provenance kind `{0}` (expected VERIFIED, ATTESTED, VALUATION or ASSUMPTION)")]
pub struct UnknownProvenanceKind(pub String);

impl FromStr for ProvenanceKind {
    type Err = UnknownProvenanceKind;

    fn from_str(s: &str) -> Result<Self, Self::Err> {
        ProvenanceKind::ALL
            .into_iter()
            .find(|kind| kind.code() == s)
            .ok_or_else(|| UnknownProvenanceKind(s.to_owned()))
    }
}

/// The provenance of one record, as the model stores it.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Provenance {
    /// How far the fact can be relied on.
    pub kind: ProvenanceKind,
    /// The document, register or report the fact comes from.
    pub source: Option<String>,
    /// Who attested or made it: the accountant, valuer or director.
    pub attested_by: Option<String>,
    /// When it was verified, attested or valued.
    pub date: Option<NaiveDate>,
}

impl Provenance {
    /// A provenance of the given kind with no further detail.
    pub const fn of(kind: ProvenanceKind) -> Self {
        Provenance {
            kind,
            source: None,
            attested_by: None,
            date: None,
        }
    }
}

/// The inputs of a result, grouped by how far they can be relied on.
///
/// `K` identifies a fact: a record id, or a (record, field) pair. Grouping
/// is deterministic (ordered sets), so a summary of the same inputs is the
/// same whatever order they were given in.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ProvenanceSummary<K: Ord> {
    by_kind: BTreeMap<ProvenanceKind, BTreeSet<K>>,
}

impl<K: Ord> Default for ProvenanceSummary<K> {
    fn default() -> Self {
        ProvenanceSummary {
            by_kind: BTreeMap::new(),
        }
    }
}

impl<K: Ord + Clone> ProvenanceSummary<K> {
    /// Summarise the given facts. A fact listed more than once with
    /// different kinds is counted under the least reliable of them.
    pub fn from_facts<'a, I>(facts: I) -> Self
    where
        I: IntoIterator<Item = (K, &'a Provenance)>,
    {
        let mut weakest: BTreeMap<K, ProvenanceKind> = BTreeMap::new();
        for (fact, provenance) in facts {
            weakest
                .entry(fact)
                .and_modify(|kind| *kind = (*kind).max(provenance.kind))
                .or_insert(provenance.kind);
        }
        let mut summary = ProvenanceSummary::default();
        for (fact, kind) in weakest {
            summary.by_kind.entry(kind).or_default().insert(fact);
        }
        summary
    }

    /// The facts of one kind.
    pub fn of_kind(&self, kind: ProvenanceKind) -> impl Iterator<Item = &K> {
        self.by_kind.get(&kind).into_iter().flatten()
    }

    /// The facts that are model or management assumptions: the inputs a
    /// reader should challenge first.
    pub fn assumptions(&self) -> impl Iterator<Item = &K> {
        self.of_kind(ProvenanceKind::Assumption)
    }

    /// How many facts there are of each kind; kinds with none are omitted.
    pub fn counts(&self) -> BTreeMap<ProvenanceKind, usize> {
        self.by_kind
            .iter()
            .map(|(kind, facts)| (*kind, facts.len()))
            .collect()
    }

    /// The least reliable kind among the facts, or `None` if there are no
    /// facts. A result is only as reliable as this.
    pub fn weakest(&self) -> Option<ProvenanceKind> {
        self.by_kind.keys().next_back().copied()
    }

    /// True when every fact is verified.
    pub fn is_fully_verified(&self) -> bool {
        self.by_kind
            .keys()
            .all(|kind| *kind == ProvenanceKind::Verified)
    }
}

/// The facts with no provenance, in order. Missing provenance is a
/// validation error (#28): the structural validation (#29) reports each of
/// these against the offending record.
pub fn missing<'a, K, I>(facts: I) -> Vec<K>
where
    K: Ord,
    I: IntoIterator<Item = (K, Option<&'a Provenance>)>,
{
    let mut out: Vec<K> = facts
        .into_iter()
        .filter_map(|(fact, provenance)| provenance.is_none().then_some(fact))
        .collect();
    out.sort();
    out.dedup();
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn codes_round_trip() {
        for kind in ProvenanceKind::ALL {
            assert_eq!(kind.code().parse::<ProvenanceKind>(), Ok(kind));
        }
        assert!("Verified".parse::<ProvenanceKind>().is_err());
    }

    #[test]
    fn summary_groups_by_kind_and_reports_assumptions() {
        let verified = Provenance::of(ProvenanceKind::Verified);
        let valuation = Provenance::of(ProvenanceKind::Valuation);
        let assumption = Provenance::of(ProvenanceKind::Assumption);
        let summary = ProvenanceSummary::from_facts([
            ("bank-a-loan", &verified),
            ("property-forced-sale", &valuation),
            ("realisation-cost", &assumption),
            ("time-to-realise", &assumption),
        ]);
        assert_eq!(
            summary.assumptions().copied().collect::<Vec<_>>(),
            ["realisation-cost", "time-to-realise"]
        );
        assert_eq!(summary.weakest(), Some(ProvenanceKind::Assumption));
        assert_eq!(summary.counts()[&ProvenanceKind::Assumption], 2);
        assert!(!summary.is_fully_verified());
    }

    #[test]
    fn a_fact_counts_under_its_least_reliable_kind() {
        let verified = Provenance::of(ProvenanceKind::Verified);
        let attested = Provenance::of(ProvenanceKind::Attested);
        let summary = ProvenanceSummary::from_facts([("x", &verified), ("x", &attested)]);
        assert_eq!(summary.of_kind(ProvenanceKind::Verified).count(), 0);
        assert_eq!(
            summary
                .of_kind(ProvenanceKind::Attested)
                .collect::<Vec<_>>(),
            [&"x"]
        );
    }

    #[test]
    fn empty_summary_is_vacuously_verified() {
        let summary = ProvenanceSummary::<u32>::from_facts([]);
        assert_eq!(summary.weakest(), None);
        assert!(summary.is_fully_verified());
    }

    #[test]
    fn missing_lists_facts_without_provenance() {
        let verified = Provenance::of(ProvenanceKind::Verified);
        let gaps = missing([(3, None), (1, Some(&verified)), (2, None), (3, None)]);
        assert_eq!(gaps, [2, 3]);
    }
}
