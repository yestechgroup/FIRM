---
key: m1-security
issue: 24
title: Model security interests (many-to-many assets ↔ obligations) in .mox
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Asset, security interest and secured obligation are distinct; relationships are many-to-many, and enforceability differs from value (#1 §2.B).

## Scope

- `security` package: `SecurityInterest` (grantor, holder or security trustee, `refers Asset[]`, `refers FinancialObligation[]`, ranking, registered/perfected flag and date, jurisdiction, enforcement restrictions, enforceability)
- General security (all-assets) and cross-collateralisation
- DD9 queries: security interests by asset, by obligation

## Acceptance criteria

- [ ] Model compiles and `just generate` succeeds
- [ ] Generated DDL, DTOs, CRUD endpoints, UI pages and CLI commands exist for the new classes
- [ ] The area's examples round-trip through the generated API (testkit / hurl)
- [ ] Bank A first-ranking / Bank B second-ranking over the same property (#1 §2.B) representable
- [ ] One obligation secured by multiple assets and one asset securing multiple obligations both round-trip

## Depends on

- {{m1-assets}}
- {{m1-obligations}}

## References

- #1 §2.B · #3 §4.1

Part of {{f-m1}} · Epic {{epic}}
