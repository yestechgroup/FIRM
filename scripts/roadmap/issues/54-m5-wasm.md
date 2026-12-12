---
key: m5-wasm
issue: 52
title: firm-wasm: engine bindings for the browser
milestone: M5 — API & visual explorer
labels: type:task,area:api
parent: f-m5
---
## Context

Run the deterministic engine client-side so the explorer reacts instantly to assumption changes (mirrors actus-wasm).

## Scope

- wasm-bindgen API: validate, run, compare, sensitivity — JSON in/out
- Size budget and build in CI

## Acceptance criteria

- [ ] Results identical to native for all fixtures (test)

## Depends on

- {{m3-stress}}
- {{m4-bond}}

## References

- actus-rs `actus-wasm`

Part of {{f-m5}} · Epic {{epic}}
