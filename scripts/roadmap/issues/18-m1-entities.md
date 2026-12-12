---
key: m1-entities
issue: 20
title: Model legal entities and group structure in .mox
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Companies, subsidiaries, parents, guarantors, lenders, trustees and other relevant entities (#3 §4.1).

## Scope

Aligned with GLEIF LEI records (Level 1 LEI-CDF 3.1; Level 2 RR-CDF 2.1 and Reporting Exceptions 2.1), Open Ownership BODS 0.4 and HR-Open `JurisdictionType`:

- `LegalEntity`: legal and other names, BODS entity type, GLEIF category and status, ISO 20275 legal form, legal jurisdiction, registration authority, LEI and LEI registration, identifiers, addresses, corporate events (including bankruptcy, insolvency and liquidation), successors, reporting exceptions, securities listings, provenance
- `Jurisdiction`: ISO 3166-1 country codelist, ISO 3166-2 subdivisions, city
- `OwnershipOrControl`: subject and interested party, BODS interests with exact or banded shares, GLEIF consolidation type, status, accounting standard and periods. Roles derive from these relationships, not stored flags
- Group structures with multiple subsidiaries and multiple shareholders
- Natural persons (BODS person records) are a follow-up

## Acceptance criteria

- [ ] Model compiles and `just generate` succeeds
- [ ] Generated DDL, DTOs, CRUD endpoints, UI pages and CLI commands exist for the new classes
- [ ] The area's examples round-trip through the generated API (testkit / hurl)

## Depends on

- {{m0-domain}}
- {{m0-workspace}}

## References

- #3 §4.1 · #1 §3

Part of {{f-m1}} · Epic {{epic}}
