---
key: m5-server
issue: 53
title: HTTP API: generated CRUD + hand-written run/compare/sensitivity endpoints
milestone: M5 — API & visual explorer
labels: type:task,area:api
parent: f-m5
---
## Context

The generated axum API already serves CRUD and OpenAPI for every model class. The analysis endpoints are hand-written and mounted on the generated router without editing `generated/`.

## Scope

- Endpoints: POST /runs (structure id + scenario id → results + trace), POST /compare, POST /sensitivity
- Load the aggregate through generated repositories → bridge → engine; respect generated auth/RLS
- Mount via the extension mechanism chosen in ADR-008 (extension points / template shadowing / hand-written router crate)
- OpenAPI for the new endpoints merged with the generated spec

## Acceptance criteria

- [ ] API integration tests against fixtures
- [ ] OpenAPI committed and drift-checked

## Depends on

- {{m3-stress}}
- {{m4-bond}}
- {{m1-generate}}

## References

- #3 §9 · ADR-008

Part of {{f-m5}} · Epic {{epic}}
