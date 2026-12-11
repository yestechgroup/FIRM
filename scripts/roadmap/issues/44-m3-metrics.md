---
key: m3-metrics
issue: 43
title: Credit metrics: recovery rate, LGD, EAD, ECL, LTV, coverage, DSCR, ICR
milestone: M3 — Scenarios & risk metrics
labels: type:task,area:analytics
parent: f-m3
---
## Context

Initial metric set from #3 §4.4, explainable and computed from structure + scenario (PD is supplied, not modelled).

## Scope

- Recovery rate and LGD per obligation/creditor from engine output
- EAD (native; ACTUS-derived in M4), ECL = PD × LGD × EAD (optionally discounted)
- LTV and collateral coverage per secured obligation
- DSCR and ICR from supplied financials (cash-flow input; ACTUS debt service in M4)
- Exposure distinctions: contractual, outstanding, expected at default, gross/net recovery, expected loss

## Acceptance criteria

- [ ] Each metric has a trace back to inputs
- [ ] Metrics for fixtures match hand calculations

## Depends on

- {{m3-scenario}}

## References

- #3 §4.4 · #1 §2.E

Part of {{f-m3}} · Epic {{epic}}
