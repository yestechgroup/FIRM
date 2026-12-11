---
key: m5-cli
title: firm-cli: run structures and scenarios from the command line
milestone: M5 — API & visual explorer
labels: type:task,area:api
parent: f-m5
---
## Context

A scriptable entry point for analysts and CI.

## Scope

- `firm validate <structure.json>`
- `firm run <structure.json> <scenario.json> [--format table|json|md] [--trace]`
- `firm compare` base vs stress

## Acceptance criteria

- [ ] CLI reproduces fixture golden outputs
- [ ] Snapshot tests of CLI output

## Depends on

- {{m3-stress}}

## References

- #3 §9

Part of {{f-m5}} · Epic {{epic}}
