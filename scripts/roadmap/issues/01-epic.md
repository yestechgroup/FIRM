---
key: epic
title: EPIC: FIRM v0.1 — first working version (MVP)
milestone: 
labels: epic
parent: 
---
> **ACTUS tells us how financial contracts behave. FIRM tells us how financial claims interact, what happens when financial obligations cannot be met, and how the resulting losses are distributed.** — #3 §11

This epic takes FIRM (Financial Insolvency & Recovery Model) from an empty repository to the **initial demonstration** described in the product brief #3 §9, building on the concept note #1.

## Goal

Construct a machine-readable model of a business with multiple creditors, senior and subordinated debt, secured and unsecured obligations, multiple collateral assets, competing security interests and a proposed new bond; simulate default; apply an insolvency recovery waterfall; and report the recovery and loss for each creditor — through an executable library/API **and** a basic visual interface where assumptions can be changed.

## Milestones

| Milestone | Feature | Exit criteria |
|---|---|---|
| M0 — Foundations & architecture | {{f-m0}} | ADRs answer the 8 architect questions in #3 §10; Rust workspace + CI green |
| M1 — Financial structure model | {{f-m1}} | Canonical examples from #1 and #3 load, validate, round-trip as JSON and snapshot `as_of` a date |
| M2 — Recovery & waterfall engine | {{f-m2}} | #1 §4 worked example reproduced exactly; invariants proven/property-tested; full explanation trace |
| M3 — Scenarios & risk metrics | {{f-m3}} | Base vs stress comparison with recovery rate, LGD, EAD, ECL, LTV, coverage, DSCR/ICR |
| M4 — ACTUS integration | {{f-m4}} | Proposed bond defined as ACTUS PAM; EAD at default date derived from `actus-engine` |
| M5 — API & visual explorer | {{f-m5}} | CLI, HTTP API, WASM and web explorer drive the same engine; Playwright e2e green |
| M6 — MVP: first working version | {{f-m6}} | #3 §7 scenario demonstrable end to end; docs; v0.1.0 released |

Dependency flow: `M0 → M1 → M2 → M3`, `M1 → M4 → M3`, `M2/M3/M4 → M5 → M6`.

## Definition of done

- [ ] The canonical issuer from #3 §7 can be constructed, with provenance (verified / attested / valuation / assumption) on every fact.
- [ ] A $2m senior unsecured 5-year fixed bullet bond is added as an ACTUS contract.
- [ ] A default is simulated and per-creditor **and** per-obligation recovery and loss are produced under at least a base and a stress scenario.
- [ ] Every figure is explainable back to obligations, assets, priority arrangements and assumptions.
- [ ] The same results are reachable via library, CLI, HTTP API and the visual explorer.
- [ ] Determinism, conservation and priority invariants pass in CI.

## Design principles (from #3 §8)

Explicit domain model · graph-based representation · deterministic execution · temporal modelling · explainability · jurisdiction awareness (NZ first, not hard-coded) · formal verification where appropriate · interoperability (ACTUS primary, FIBO informed).

## Explicitly out of scope (from #3 §9)

Automated credit ratings · full IFRS 9 compliance · Basel regulatory capital · ML PD models · insolvency case management · automated legal interpretation · portfolio optimisation.

## References

- #1 — Getting firm on what is FIRM (concept and architecture)
- #2 — Rust quant/risk crate survey
- #3 — Product brief
- [`yestechgroup/actus-rs`](https://github.com/yestechgroup/actus-rs) — contractual layer
- `ROADMAP.md` in this repository mirrors this epic; `scripts/roadmap/` regenerates it.
