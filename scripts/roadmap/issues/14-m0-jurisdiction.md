---
key: m0-jurisdiction
issue: 16
title: ADR-005: Jurisdiction-specific insolvency rules as pluggable rulesets
milestone: M0 — Foundations & architecture
labels: type:adr,area:rules
parent: f-m0
---
## Context

#3 §8.6 and §10 Q5: accommodate jurisdiction rules (initially New Zealand) without coupling them to the core engine.

## Scope

- `JurisdictionRules` trait: statutory priority classes, preferential claims, cost treatment, enforceability tests
- How rules are selected (by entity jurisdiction / proceeding type) and versioned
- NZ reference points (Companies Act 1993 Sch 7 preferential claims, PPSA 1999 priority) as illustrative — not legal advice
- Generic ruleset for tests and other jurisdictions

## Acceptance criteria

- [ ] `docs/adr/005-jurisdiction-rules.md` accepted
- [ ] Core engine depends only on the trait; no jurisdiction constants in `firm-engine`

## Depends on

- {{m0-waterfall}}

## References

- #3 §8.6, §10 Q5 · #1 §2.D

Part of {{f-m0}} · Epic {{epic}}
