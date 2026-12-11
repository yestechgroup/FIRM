---
key: m1-assets
issue: 23
title: Model assets, collateral and valuations in .mox
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

FIRM must understand assets available to satisfy obligations and distinguish market value from recoverable value under distress (#3 §4.2).

## Scope

- `collateral` package: `Asset` (classification enum: property, equipment, receivables, inventory, cash, securities, IP; owner entity)
- `Valuation` class contained by `Asset`: basis (market, liquidation/forced-sale), amount, date, source, provenance — multiple per asset
- Realisation cost and time-to-realise attributes; depreciation/impairment as valuation adjustments

## Acceptance criteria

- [ ] Model compiles and `just generate` succeeds
- [ ] Generated DDL, DTOs, CRUD endpoints, UI pages and CLI commands exist for the new classes
- [ ] The area's examples round-trip through the generated API (testkit / hurl)
- [ ] Example: $2m market / $1.5m forced-sale property from #3 §4.2

## Depends on

- {{m1-entities}}

## References

- #3 §4.2 · #1 §2.B

Part of {{f-m1}} · Epic {{epic}}
