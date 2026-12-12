---
key: m3-scenario
issue: 41
title: Scenario specification (assumptions modelled in .mox)
milestone: M3 — Scenarios & risk metrics
labels: type:task,area:analytics
parent: f-m3
---
## Context

Results must be calculated from explicitly supplied assumptions and be reproducible (#3 §4.4, §8.3). Scenarios are user data, so they live in the model and get generated persistence, API and UI.

## Scope

- `scenario` package: `Scenario` and `Assumption` classes — asset-class haircuts, valuation basis, cost assumptions, recovery period, discount rate, default date, PD inputs — all with provenance `assumption`
- Generated CRUD for scenarios; engine consumes the domain types via the bridge
- Scenario + structure + model version ⇒ identical result (hashable run identity)

## Acceptance criteria

- [ ] Scenarios created via the generated UI/API run through the engine
- [ ] Same inputs produce byte-identical results (test)

## Depends on

- {{m2-trace}}

## References

- #3 §4.4, §4.5, §8.3

Part of {{f-m3}} · Epic {{epic}}
