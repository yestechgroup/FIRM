---
key: m5-run-model
issue: 63
title: Model recovery run results in .mox
milestone: M5 — API & visual explorer
labels: type:task,area:model,area:api
parent: f-m5
---
## Context

Manual HTTP functions may only return primitives, codelists or entities ([codegraph `docs/custom-endpoints.md`](https://github.com/magick93/codegraph/blob/master/docs/custom-endpoints.md)). Modelling run results as entities makes them valid function outputs and gives persisted, browsable runs through the generated API and UI for free.

## Scope

- `RecoveryRun`: refers structure and scenario; run identity hash; model version; status; totals (claims, recoveries, losses); explanation trace as `Json`
- `RecoveryRun` contains `CreditorRecovery[]` (creditor, claim, gross recovery, net recovery, loss, recovery rate) and `ObligationRecovery[]`
- `SensitivityRun` (parameter, range, steps) contains `SensitivityPoint[]` (value, per-creditor recovery summary)
- Optional comparison entity linking a base and a stress run with deltas

## Acceptance criteria

- [ ] Model compiles and `just generate` succeeds
- [ ] Generated CRUD lists runs and shows their recoveries
- [ ] Engine output maps losslessly onto these entities (test)

## Depends on

- {{m2-trace}}
- {{m3-stress}}

## References

- [codegraph `docs/custom-endpoints.md`](https://github.com/magick93/codegraph/blob/master/docs/custom-endpoints.md) (limits) · #3 §4.3 output

Part of {{f-m5}} · Epic {{epic}}
