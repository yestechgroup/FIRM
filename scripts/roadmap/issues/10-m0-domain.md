---
key: m0-domain
title: ADR-002: Canonical domain model
milestone: M0 — Foundations & architecture
labels: type:adr,area:model
parent: f-m0
---
## Context

#3 §10 Q1: what is the canonical representation of financial entities, obligations, claims, collateral, security interests and priority arrangements? #1 §3 proposes the entity types LegalEntity, FinancialObligation, CapitalInstrument, SecurityInterest, CollateralAsset, Guarantee, CreditSupport, Claim, PriorityArrangement, NettingSet, DefaultEvent, RecoveryDistribution.

## Scope

- Define each entity, its identity, required/optional attributes and invariants
- Distinguish Asset vs SecurityInterest vs SecuredObligation (many-to-many) per #1 §2.B
- Distinguish obligor vs ultimate loss bearer (guarantees) per #1 §2.C
- Seniority as a *relationship* with context (entity, asset pool, jurisdiction, agreement, effective dates, conditions, legal basis), not an enum
- Provenance model: verified / accountant-attested / third-party valuation / model assumption (#3 §6)
- Money (`rust_decimal`, currency), dates (`chrono`), identifiers

## Acceptance criteria

- [ ] `docs/adr/002-domain-model.md` accepted with an entity-relationship diagram
- [ ] Each of the #3 §4.1 concepts maps to a model element
- [ ] Canonical examples (#1 §4, #3 §3, #3 §7) expressed in the model on paper

## Depends on

- {{m0-standards}}

## References

- #1 §2, §3 · #3 §4.1, §6, §10 Q1

Part of {{f-m0}} · Epic {{epic}}
