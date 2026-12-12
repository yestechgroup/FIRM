---
key: m2-trace
issue: 39
title: Explanation trace for every recovery figure
milestone: M2 — Recovery & waterfall engine
labels: type:task,area:engine
parent: f-m2
---
## Context

Users must be able to trace an outcome back to obligations, assets, priority arrangements and assumptions (#3 §8.5).

## Scope

- Structured trace: steps (realise, deduct, allocate) with inputs, rule applied, amounts, provenance of inputs
- Per-creditor and per-obligation breakdown: claim, gross recovery, net recovery, loss
- Human-readable rendering (text/markdown) and JSON

## Acceptance criteria

- [ ] Every amount in the result is reachable from the trace
- [ ] Trace for #1 §4 matches the worked explanation

## Depends on

- {{m2-guarantees}}
- {{m2-intercreditor}}
- {{m2-rules}}

## References

- #3 §4.3 output, §8.5

Part of {{f-m2}} · Epic {{epic}}
