---
key: m1-security
title: Model security interests (many-to-many assets ↔ obligations)
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

Asset, security interest and secured obligation are distinct; relationships are many-to-many, and enforceability differs from value (#1 §2.B).

## Scope

- `SecurityInterest`: grantor, holder (or security trustee), assets, secured obligations, ranking, registered/perfected flag and date, jurisdiction, enforcement restrictions
- Cross-collateralisation and all-assets (general security) interests
- Enforceability as an explicit attribute/assumption

## Acceptance criteria

- [ ] Bank A first-ranking / Bank B second-ranking over the same property (#1 §2.B) representable
- [ ] One obligation secured by multiple assets and one asset securing multiple obligations both tested

## Depends on

- {{m1-assets}}
- {{m1-obligations}}

## References

- #1 §2.B · #3 §4.1

Part of {{f-m1}} · Epic {{epic}}
