---
key: m1-assets
title: Model assets, collateral and valuations
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

FIRM must understand assets available to satisfy obligations and distinguish market value from recoverable value under distress (#3 §4.2).

## Scope

- `Asset` with classification (property, equipment, receivables, inventory, cash, securities, IP), owner entity
- `Valuation` records: market value, liquidation/forced-sale value, date, source, provenance; multiple valuations per asset
- Realisation cost and time-to-realise assumptions; depreciation/impairment as valuation adjustments

## Acceptance criteria

- [ ] Example: $2m market / $1.5m forced-sale property from #3 §4.2
- [ ] Selecting a valuation basis is explicit, never implicit

## Depends on

- {{m1-entities}}

## References

- #3 §4.2 · #1 §2.B

Part of {{f-m1}} · Epic {{epic}}
