---
key: m4-adapter
issue: 46
title: firm-actus adapter: link ACTUS contracts to FIRM obligations
milestone: M4 — ACTUS integration
labels: type:task,area:actus
parent: f-m4
---
## Context

FIRM should consume ACTUS-compatible contract definitions and avoid a competing contract representation (#3 §5).

## Scope

- Add `actus-model`/`actus-engine` dependency (per ADR-006) to hand-written `firm-actus` only
- Read ACTUS contract terms from the obligation's `Json` field and validate them with actus-rs
- Validation: currency, counterparty and role consistency between ACTUS terms and the FIRM structure

## Acceptance criteria

- [ ] PAM, ANN and LAM loans attach to obligations in a fixture
- [ ] Mismatches produce typed errors

## Depends on

- {{m0-actus}}
- {{m1-fixtures}}

## References

- #3 §5 integration req. 1–3 · actus-rs `actus_engine::evaluate`

Part of {{f-m4}} · Epic {{epic}}
