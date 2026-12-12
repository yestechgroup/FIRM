---
key: m5-server
issue: 53
title: Run / compare / sensitivity as manual HTTP functions
milestone: M5 — API & visual explorer
labels: type:task,area:api
parent: f-m5
---
## Context

The generated axum API serves CRUD and OpenAPI for every model class. The analysis endpoints are manual HTTP functions ([codegraph `docs/custom-endpoints.md`](https://github.com/magick93/codegraph/blob/master/docs/custom-endpoints.md)): declared once in the model, they get a route, an OpenAPI entry, inherited auth/RLS and a typed implementation slot in codegraph's write-once `manual.rs`.

## Scope

- `model/firm_api.rosetta`: `func Run` (structureId, scenarioId → `RecoveryRun`), `func Compare` (baseRunId, stressRunId → comparison/`RecoveryRun`), `func Sensitivity` (structureId, scenarioId, parameter, from, to, steps → `SensitivityRun`)
- `domains.toml`: `[functions."Run"]` etc. with `implementation = "manual"`, `exposure = "http"`
- Implement `ManualImpls` in write-once `functions/manual.rs`: `ctx.scoped()` RLS transaction → load the `FinancialStructure` aggregate via generated repositories → `firm-model` bridge → `firm-engine` / `firm-analytics` → persist and return the run entity
- Keep `manual.rs` thin: the logic lives in hand-written crates reached via `extra_dependencies`
- `custom_routes` / `handwritten_routes.rs` only if something cannot be modelled

## Acceptance criteria

- [ ] `POST /api/v1/{domain}/run|compare|sensitivity` appear in the generated OpenAPI
- [ ] API integration tests against fixtures
- [ ] Signature changes in the model fail compilation in `manual.rs` rather than drifting

## Depends on

- {{m5-run-model}}
- {{m4-bond}}
- {{m1-generate}}

## References

- [codegraph `docs/custom-endpoints.md`](https://github.com/magick93/codegraph/blob/master/docs/custom-endpoints.md) · ADR-008

Part of {{f-m5}} · Epic {{epic}}
