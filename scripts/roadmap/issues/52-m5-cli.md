---
key: m5-cli
issue: 51
title: CLI: generated CRUD plus run/compare commands
milestone: M5 — API & visual explorer
labels: type:task,area:api
parent: f-m5
---
## Context

codegraph generates the CLI (login, profiles, per-entity CRUD). We add the analysis commands.

## Scope

- Generated CRUD commands for structures and scenarios (no hand-written CRUD)
- `run <structure> <scenario>` and `compare` commands calling the run/compare endpoints — via IFML `command` declarations if they can resolve to the hand-written routes, otherwise a hand-written subcommand module
- Table / JSON / markdown output with optional trace

## Acceptance criteria

- [ ] CLI reproduces fixture golden outputs
- [ ] Covered by `testkit -- cli`

## Depends on

- {{m5-server}}

## References

- #3 §9 · [magick93/codegraph](https://github.com/magick93/codegraph) README (generated app CLI, IFML commands)

Part of {{f-m5}} · Epic {{epic}}
