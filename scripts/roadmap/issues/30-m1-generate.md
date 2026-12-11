---
key: m1-generate
issue: 61
title: Full-stack generation from the FIRM model is green
milestone: M1 — Financial structure model
labels: type:task,area:infra,area:model
parent: f-m1
---
## Context

With the model in place, the generated application must build and pass codegraph's own harness before we add hand-written logic on top.

## Scope

- Profile tuned for FIRM (generators on/off, Decimal mapping, UI descriptors/overrides for readable labels)
- Migrations apply to Postgres; CRUD API, UI pages and CLI commands exist for every structure class
- `cargo run -p testkit -- api` green; generated Playwright CRUD specs green (`testkit -- ui`)
- Regeneration is deterministic (drift check in CI)

## Acceptance criteria

- [ ] `testkit api` and the generated CRUD e2e pass in CI
- [ ] An analyst can create the #1 §4 structure through the generated UI

## Depends on

- {{m1-ddd}}

## References

- [magick93/codegraph](https://github.com/magick93/codegraph) (README, `docs/systems-and-generators.md`, `docs/pherolang-upgrade.md`)
- [yestechgroup/pherolang](https://github.com/yestechgroup/pherolang)

Part of {{f-m1}} · Epic {{epic}}
