---
key: m0-standards
issue: 12
title: ADR-001: Standards reuse — map FIBO, Basel CRE22 and ACTUS concepts
milestone: M0 — Foundations & architecture
labels: type:adr,type:research,area:model
parent: f-m0
---
## Context

#1 recommends a systematic examination of FIBO's ontology for debt, collateral, security interests, guarantees and financial claims before designing our own model, so we know what to reuse and what to invent. #3 §10 Q2 asks the same.

## Scope

- Survey FIBO modules (FND Agreements/Parties, FBC Debt, LOAN, SEC) for: legal entity, obligation, debt instrument, collateral, security interest/lien, guarantee, claim, seniority
- Survey ACTUS credit-enhancement types (CEG, CEC, MAR, REP), credit events and risk-factor observer as implemented in actus-rs
- Survey Basel CRE22 (credit risk mitigation) terminology: eligible collateral, haircuts, guarantees, netting
- Note LEI (ISO 17442) for entity identification
- Produce a concept mapping table: FIRM concept → FIBO IRI / ACTUS term / Basel term → reuse | align | invent

## Acceptance criteria

- [ ] `docs/adr/001-standards-reuse.md` accepted with the mapping table
- [ ] Clear list of concepts FIRM must invent (expected: contextual priority, recovery waterfall, enforcement, distribution trace)
- [ ] Naming conventions for the domain model agreed

## References

- #1 §1, §6 · #3 §8.8, §10 Q2
- https://spec.edmcouncil.org/fibo/
- https://www.bis.org/basel_framework/chapter/CRE/22.htm

Part of {{f-m0}} · Epic {{epic}}
