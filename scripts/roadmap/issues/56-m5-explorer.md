---
key: m5-explorer
issue: 54
title: Explorer pages on the generated UI: structure graph, waterfall, assumption controls, trace
milestone: M5 — API & visual explorer
labels: type:task,area:ui
parent: f-m5
---
## Context

The generated SvelteKit app provides CRUD pages for every class, including persisted runs. The explorer adds the visual analysis that lets someone see how assumption changes affect creditor recoveries (#3 §9).

## Scope

- Structure graph view (entities, obligations, assets, security interests, guarantees, priority edges) linking to generated detail pages
- Waterfall / recovery chart per creditor and obligation, reading persisted `RecoveryRun`s through the generated API
- Assumption controls (haircuts, costs, recovery period, default date) re-running instantly via WASM, with a button to save a run through the `Run` function
- Trace drill-down from any figure; provenance badges (verified/attested/valuation/assumption)
- Added as hand-written routes/components alongside the generated app (template shadowing only where unavoidable)

## Acceptance criteria

- [ ] Demo flow works in the browser with the #3 §7 fixture
- [ ] Regenerating does not overwrite explorer code

## Depends on

- {{m5-wasm}}
- {{m5-server}}

## References

- #3 §9

Part of {{f-m5}} · Epic {{epic}}
