---
key: m3-scenario
title: Scenario specification (assumptions as data)
milestone: M3 — Scenarios & risk metrics
labels: type:task,area:analytics
parent: f-m3
---
## Context

Results must be calculated from explicitly supplied assumptions and be reproducible (#3 §4.4, §8.3).

## Scope

- `Scenario`: asset-class haircuts, valuation basis, cost assumptions, recovery period, discount rate, default date, PD inputs
- Versioned, serde-serialisable, with provenance (all assumptions)
- Scenario + structure + model version ⇒ identical result (hashable run identity)

## Acceptance criteria

- [ ] Scenario JSON schema published
- [ ] Same inputs produce byte-identical results (test)

## Depends on

- {{m2-trace}}

## References

- #3 §4.4, §4.5, §8.3

Part of {{f-m3}} · Epic {{epic}}
