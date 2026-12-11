# FIRM roadmap to the first working version (v0.1.0)

> **ACTUS tells us how financial contracts behave. FIRM tells us how financial
> claims interact, what happens when financial obligations cannot be met, and
> how the resulting losses are distributed.**

FIRM (Financial Insolvency & Recovery Model) is an executable model of an
organisation's financial structure and the consequences of financial distress.
It sits next to [ACTUS](https://www.actusfrf.org/) (via
[`actus-rs`](https://github.com/yestechgroup/actus-rs)): ACTUS covers the
contractual layer, and FIRM covers the structural layer (who owes whom, what
secures what, how claims rank) and the risk layer (default, recovery, loss,
scenarios). The background is in issue #1 (concept) and issue #3 (product
brief).

The GitHub milestones match the sections below one to one. The tracking epic
and every task are generated from `scripts/roadmap/issues/*.md` by
`scripts/roadmap/create-roadmap.py`. That script is idempotent and matches
existing items by title, so edit the issue files and run it again.

## Target: the initial demonstration (#3 §9)

Build a model of a business with:

- several creditors
- senior and subordinated debt
- secured and unsecured obligations
- several collateral assets
- competing security interests
- a proposed new bond

Then simulate a default, apply an insolvency recovery waterfall and calculate
the recovery and loss for each creditor. All of this goes through an
executable library/API **and** a basic visual explorer.

### Definition of done

- The canonical issuer from #3 §7 is built, and every fact in it carries
  provenance: verified, attested, valuation or assumption.
- A $2m senior unsecured, five-year, fixed-rate bullet bond is added as an
  ACTUS PAM.
- A default is simulated, giving recovery and loss for each creditor and for
  each obligation, under a base scenario and a stress scenario.
- Every figure can be explained back to obligations, assets, priority
  arrangements and assumptions.
- The library, CLI, HTTP API and visual explorer all reach the same results.
- The determinism, conservation and priority invariants pass in CI.

### Explicitly out of scope for v0.1

Automated credit ratings · full IFRS 9 compliance · Basel regulatory capital ·
ML PD models · insolvency case management · automated legal interpretation ·
portfolio optimisation.

## Architecture at a glance

```
            ACTUS contracts (actus-rs)            Structure JSON (+ provenance)
                     │                                     │
                firm-actus ──── EAD, cash flows ────► firm-model (typed temporal graph)
                     ▲                                     │ as_of(date)
           credit events                                    ▼
                     └──────────────────────────── firm-engine ◄── firm-rules (Generic, NZ)
                                                     │  default → realise → secured pools →
                                                     │  deficiency → preferential → unsecured →
                                                     │  subordinated → equity  (+ trace)
                                                     ▼
                                               firm-analytics (scenarios, stress, metrics)
                                                     │
                             ┌───────────────┬───────┴───────┬────────────────┐
                          firm-cli       firm-server     firm-wasm ──► web explorer
```

Principles (#3 §8):

- an explicit domain model
- a graph representation
- deterministic, pure execution (no I/O, no clock, no randomness)
- temporal modelling
- explainability
- jurisdiction awareness with pluggable rules, NZ first
- formal verification of the distribution invariants
- ACTUS as the main integration, with FIBO informing the model

## Milestones

### M0 — Foundations & architecture

Answer the eight architect questions from #3 §10 as ADRs, and scaffold the
workspace.

- ADR-001 Standards reuse (FIBO, Basel CRE22, ACTUS concept mapping)
- ADR-002 Canonical domain model
- ADR-003 Graph representation
- ADR-004 Waterfall representation and execution
- ADR-005 Jurisdiction rulesets
- ADR-006 ACTUS integration boundary
- ADR-007 Verification strategy and invariant catalogue
- A Cargo workspace (`firm-model`, `firm-engine`, `firm-rules`,
  `firm-analytics`, `firm-actus`, `firm-cli`, `firm-wasm`, `firm-server`),
  with CI covering fmt, clippy, tests, cargo-deny and MSRV

**Exit:** the ADRs are accepted and CI is green.

### M1 — Financial structure model (`firm-model`)

- Legal entities and group structure
- Obligations and capital instruments
- Claims
- Assets and valuations (market value vs liquidation value)
- Security interests (many-to-many)
- Guarantees
- Contextual priority arrangements and intercreditor agreements
- The temporal `as_of(date)` view
- Provenance on every fact
- Validation and a JSON Schema
- Canonical fixtures: #1 §4, #3 §3 Business A/B, #3 §7 issuer

**Exit:** the fixtures load, validate, round-trip and take snapshots.

### M2 — Recovery & waterfall engine (`firm-engine`, `firm-rules`)

- Default and acceleration
- Asset realisation
- Distribution primitives (sequential, pro-rata, caps, residual)
- Secured pools, including competing and overlapping security
- Deficiency, preferential, unsecured, subordinated and equity classes
- Guarantee recourse
- Intercreditor turnover
- A `JurisdictionRules` trait with Generic and illustrative NZ rulesets
- An explanation trace
- Invariant suite: proptest, Kani and golden tests

**Exit:** the #1 §4 example is reproduced exactly (A 600k/0, B 50k/200k, C
0/300k), and the invariants are enforced in CI.

### M3 — Scenarios & risk metrics (`firm-analytics`)

- A versioned scenario spec
- The stress runner and comparison, e.g. property −20% and a recovery period
  stretched from 6 to 24 months
- Metrics:
  - recovery rate, LGD, EAD
  - ECL from a supplied PD
  - LTV and collateral coverage
  - DSCR and ICR
- Basic concentration measures
- A reuse spike on the crates listed in #2

**Exit:** a base-vs-stress report for the #3 §7 issuer.

### M4 — ACTUS integration (`firm-actus`)

- Link ACTUS contracts to FIRM obligations
- EAD at the default date from `actus_engine::evaluate`
- FIRM defaults passed in as ACTUS credit events
- The proposed bond as a PAM
- ACTUS cash flows feeding DSCR/ICR

**Exit:** the bond is defined in ACTUS, and its EAD and debt service come
from `actus-rs`.

### M5 — API & visual explorer

- `firm-cli`
- `firm-wasm`
- `firm-server` (axum + OpenAPI)
- The web explorer:
  - a structure graph
  - a waterfall chart
  - assumption controls
  - trace drill-down
  - provenance badges
- Playwright end-to-end test

**Exit:** all four interfaces give identical results, and the e2e test is
green.

### M6 — MVP: first working version

- An end-to-end demonstration of the #3 §7 scenario
- Docs: README, architecture, domain reference, tutorial
- The v0.1.0 release

**Exit:** the definition of done above is met.

## Dependency flow

```
M0 ─► M1 ─► M2 ─► M3 ─┐
        └──► M4 ──────┼─► M5 ─► M6
```

## After v0.1 (not planned yet)

- Monte Carlo and portfolio-level loss distributions
- PD models
- Securitisation and tranching
- Netting sets
- More jurisdictions
- A waterfall DSL
- Persistence and monitoring feeds for the exchange
- Exposing FIRM to exchange participants (accountants, banks, fund managers)
