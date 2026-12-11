---
key: m0-actus
title: ADR-006: ACTUS integration boundary
milestone: M0 — Foundations & architecture
labels: type:adr,area:actus
parent: f-m0
---
## Context

#3 §10 Q6: what is the cleanest interface between contractual cash-flow modelling and FIRM's structural model? actus-rs exposes `actus_engine::evaluate(...) -> Vec<ContractEvent>` (payoff + post-event `ContractState`) and a `RiskFactorProvider` with `observed_credit_events`.

## Scope

- FIRM obligation ↔ ACTUS contract link (contract ID, role, terms)
- What FIRM consumes: notional outstanding, accrued interest, scheduled cash flows, credit-event-driven state
- What FIRM supplies back: credit events (default date, acceleration) via `observed_credit_events`
- Obligations not representable in ACTUS (e.g. statutory claims, trade creditors) remain native FIRM obligations
- Dependency strategy: git dependency on actus-rs vs crates.io release

## Acceptance criteria

- [ ] `docs/adr/006-actus-boundary.md` accepted with a sequence diagram
- [ ] `firm-model` has no compile-time dependency on actus-rs (adapter crate only)

## Depends on

- {{m0-domain}}

## References

- #3 §5, §10 Q6 · #1 §5
- https://github.com/yestechgroup/actus-rs

Part of {{f-m0}} · Epic {{epic}}
