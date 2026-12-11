---
key: m0-domain
issue: 13
title: ADR-002: Canonical domain model in Pherolang (.mox/.ddd)
milestone: M0 — Foundations & architecture
labels: type:adr,area:model
parent: f-m0
---
## Context

#3 §10 Q1: what is the canonical representation of financial entities, obligations, claims, collateral, security interests and priority arrangements? #1 §3 proposes LegalEntity, FinancialObligation, CapitalInstrument, SecurityInterest, CollateralAsset, Guarantee, CreditSupport, Claim, PriorityArrangement, NettingSet, DefaultEvent, RecoveryDistribution. The model is authored in Pherolang (ADR-008), so this ADR maps each concept onto `.mox` and `.ddd` constructs.

## Scope

- Map each concept to a `.mox` class / enum (codelist) / `register` / value object and its relationships (`contains`, `refers`, `opposite`, cardinality, `{ set }`)
- Package split: `entities`, `obligations`, `collateral`, `security`, `credit_support`, `priority`, `provenance`, `scenario`
- Asset vs SecurityInterest vs SecuredObligation (many-to-many) per #1 §2.B — SecurityInterest is a class referring to both
- Obligor vs ultimate loss bearer (guarantees) per #1 §2.C
- Seniority as a `PriorityArrangement` class with context (entity, pool, jurisdiction, agreement, effective dates, conditions, legal basis) — never an enum on a loan
- `.ddd` design: `FinancialStructure` aggregate root and membership, repositories, invariants (DD5)
- Which concepts are stored vs derived at run time (e.g. claims, recovery distributions)
- Money (`codegraph_stdlib.Decimal` + currency), dates (`Date`), identifiers

## Acceptance criteria

- [ ] `docs/adr/002-domain-model.md` accepted with an entity-relationship diagram and the concept → `.mox` mapping
- [ ] Each of the #3 §4.1 concepts maps to a model element
- [ ] Canonical examples (#1 §4, #3 §3, #3 §7) expressed in the model on paper

## Depends on

- {{m0-standards}}
- {{m0-codegraph}}

## References

- #1 §2, §3 · #3 §4.1, §6, §10 Q1
- [magick93/codegraph](https://github.com/magick93/codegraph) (README, `docs/systems-and-generators.md`, `docs/pherolang-upgrade.md`)
- [yestechgroup/pherolang](https://github.com/yestechgroup/pherolang)

Part of {{f-m0}} · Epic {{epic}}
