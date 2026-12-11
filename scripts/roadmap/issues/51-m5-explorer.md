---
key: m5-explorer
title: Web explorer: structure graph, waterfall view, assumption controls, trace drill-down
milestone: M5 — API & visual explorer
labels: type:task,area:ui
parent: f-m5
---
## Context

The basic visual interface should let someone explore the financial structure and see how assumption changes affect creditor recoveries (#3 §9).

## Scope

- Structure graph view (entities, obligations, assets, security interests, guarantees, priority edges)
- Waterfall / recovery chart per creditor and obligation (recovery vs loss)
- Assumption controls (haircuts, costs, recovery period, default date) re-running via WASM
- Trace drill-down from any figure; provenance badges (verified/attested/valuation/assumption)
- Load fixtures or upload JSON; follow actus-web stack where practical

## Acceptance criteria

- [ ] Demo flow works in the browser with the #3 §7 fixture

## Depends on

- {{m5-wasm}}

## References

- #3 §9 · actus-rs `actus-web`

Part of {{f-m5}} · Epic {{epic}}
