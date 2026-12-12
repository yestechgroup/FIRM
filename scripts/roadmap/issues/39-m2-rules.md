---
key: m2-rules
issue: 38
title: JurisdictionRules trait with generic and illustrative NZ rulesets (firm-rules)
milestone: M2 — Recovery & waterfall engine
labels: type:task,area:rules
parent: f-m2
---
## Context

Jurisdiction-specific priorities plug into the engine without being hard-coded (ADR-005, #3 §8.6).

## Scope

- `JurisdictionRules` trait implemented by `GenericRules` and `NzRules`
- NZ: liquidator costs and preferential claims classes (Companies Act 1993 Sch 7) as configurable, versioned parameters; PPSA-style priority by registration
- Clear disclaimer: illustrative, not legal advice

## Acceptance criteria

- [ ] Same structure yields different distributions under Generic vs NZ rules (test)
- [ ] `firm-engine` has no NZ-specific code

## Depends on

- {{m0-jurisdiction}}
- {{m2-unsecured}}

## References

- #3 §8.6 · #1 §2.D

Part of {{f-m2}} · Epic {{epic}}
