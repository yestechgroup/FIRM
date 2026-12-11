---
key: m4-cashflows
issue: 50
title: ACTUS cash flows into debt service metrics
milestone: M4 — ACTUS integration
labels: type:task,area:actus
parent: f-m4
---
## Context

Debt service obligations and DSCR/ICR should use contractual cash flows rather than manual inputs (#3 §7 step 4).

## Scope

- Aggregate scheduled interest and principal across linked contracts per period
- DSCR/ICR in `firm-analytics` consume these when available

## Acceptance criteria

- [ ] DSCR for the #3 §7 issuer computed from ACTUS schedules + supplied operating cash flow

## Depends on

- {{m4-ead}}
- {{m3-metrics}}

## References

- #3 §7 step 4, §4.4

Part of {{f-m4}} · Epic {{epic}}
