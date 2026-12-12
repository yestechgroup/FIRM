---
key: m2-secured
issue: 34
title: Secured waterfall per collateral pool (competing and overlapping security)
milestone: M2 — Recovery & waterfall engine
labels: type:task,area:engine
parent: f-m2
---
## Context

Distribute each pool's net proceeds to secured creditors by security ranking; support multiple pools and cross-collateralisation (#3 §4.3 steps 3–4).

## Scope

- Build collateral pools from security interests in the snapshot
- Rank competing security interests per pool via priority resolution
- Cross-collateralised obligations: allocation across pools without double counting
- Surplus from a pool flows to the next-ranking interest, then to the general estate

## Acceptance criteria

- [ ] #1 §4 example exact: A 600k/0, B 50k/200k
- [ ] No asset distributed more than once (property test)

## Depends on

- {{m2-realisation}}
- {{m2-primitives}}

## References

- #1 §4 · #3 §4.3

Part of {{f-m2}} · Epic {{epic}}
