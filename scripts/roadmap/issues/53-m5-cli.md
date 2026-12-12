---
key: m5-cli
issue: 51
title: CLI: generated CRUD and analysis commands
milestone: M5 — API & visual explorer
labels: type:task,area:api
parent: f-m5
---
## Context

codegraph generates the CLI (login, profiles, per-entity CRUD) and, from IFML `command` declarations whose `on run` action names a manual HTTP function, the analysis subcommands too ([codegraph `docs/custom-endpoints.md`](https://github.com/magick93/codegraph/blob/master/docs/custom-endpoints.md)). No hand-written CLI code.

## Scope

- `cli.ifml`: `command "analysis"` with `run`, `compare` and `sensitivity` subcommands; options bind to function inputs by name; `on run -> action("Run")` etc.; `output: json`
- Generated CRUD commands for structures, scenarios and runs
- Help text, docs and completions from the generated `cli/docs/`

## Acceptance criteria

- [ ] `firm analysis run --structure-id … --scenario-id …` reproduces fixture golden outputs
- [ ] Covered by `testkit -- cli`

## Depends on

- {{m5-server}}

## References

- [codegraph `docs/custom-endpoints.md`](https://github.com/magick93/codegraph/blob/master/docs/custom-endpoints.md) · #3 §9

Part of {{f-m5}} · Epic {{epic}}
