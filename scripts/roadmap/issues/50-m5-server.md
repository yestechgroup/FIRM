---
key: m5-server
title: firm-server: HTTP JSON API
milestone: M5 — API & visual explorer
labels: type:task,area:api
parent: f-m5
---
## Context

An executable API for internal systems (#3 §9).

## Scope

- axum endpoints: POST /structures/validate, POST /runs, POST /compare, GET /fixtures
- OpenAPI description
- Stateless; no persistence in MVP

## Acceptance criteria

- [ ] API integration tests against fixtures
- [ ] OpenAPI spec committed

## Depends on

- {{m3-stress}}
- {{m4-bond}}

## References

- #3 §9

Part of {{f-m5}} · Epic {{epic}}
