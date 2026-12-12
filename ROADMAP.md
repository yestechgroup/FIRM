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

FIRM is **model-driven**. The entities are modelled in **Pherolang**, one
folder per domain (`model/<domain>/<domain>.mox` for classes and enums,
`model/<domain>/<domain>.ddd` for aggregates, repositories and invariants). **[codegraph](https://github.com/magick93/codegraph)**
generates the boilerplate from that model: domain types, Postgres
persistence, REST API, CRUD UI, CLI, tests and the ops harness. The
financial logic is hand-written in pure Rust. The analysis endpoints are
manual HTTP functions declared in `model/firm_api.rosetta`, and their CLI
commands are declared in `cli.ifml` (see codegraph's
[custom endpoints guide](https://github.com/magick93/codegraph/blob/master/docs/custom-endpoints.md)).
ADR-008 (#59) records this decision.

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
- Structures are entered and stored through the generated UI and API. There
  is no hand-written CRUD.
- The library, CLI, HTTP API and visual explorer all reach the same results.
- The determinism, conservation and priority invariants pass in CI.
- Regenerating from the model produces no drift.

### Explicitly out of scope for v0.1

Automated credit ratings · full IFRS 9 compliance · Basel regulatory capital ·
ML PD models · insolvency case management · automated legal interpretation ·
portfolio optimisation.

## Architecture at a glance

```
 model/<domain>/*.mox, *.ddd, queries/*.sql,
 model/deploy/firm.deploy ──(firm-graph = codegraph wrapper)──────► generated/
   (source of truth, Pherolang)                                       ├─ domain-types crate (serde, Decimal, garde)
                                                                      ├─ Postgres migrations, cornucopia queries, repositories
                                                                      ├─ Cloudflare Workers per domain + gateway:
                                                                      │  axum REST API (CRUD, QUERY read models) + OpenAPI
                                                                      ├─ SvelteKit CRUD UI, CLI, Playwright, seed
                                                                      └─ ops testkit
                                                                                 │ domain types
   ACTUS contracts (actus-rs)                                                    ▼
          │                                                    firm-model (bridge → temporal in-memory graph,
     firm-actus ──── EAD, cash flows ─────────────────────────►  as_of, structural validation)
          ▲                                                                      │
   credit events                                                                 ▼
          └──────────────────────────────────────────── firm-engine ◄── firm-rules (Generic, NZ)
                                                          │  default → realise → secured pools → deficiency →
                                                          │  preferential → unsecured → subordinated → equity (+ trace)
                                                          ▼
                                                    firm-analytics (scenarios, stress, metrics)
                                                          │
        model/firm_api.rosetta + cli.ifml ─► generated run/compare/sensitivity routes, OpenAPI, CLI commands
                       hand-written: ManualImpls in write-once manual.rs (load → bridge → engine → persist
                       RecoveryRun), firm-wasm, explorer pages (graph, waterfall, sliders, trace)
```

| Generated by codegraph | Hand-written |
|---|---|
| Domain types, codelists, validation | `firm-model`: bridge, `as_of`, structural validation, derived claims |
| Migrations, ORM, repositories, services | `firm-engine`, `firm-rules`, `firm-analytics`, `firm-actus` (all pure Rust) |
| REST API (CRUD) + OpenAPI | |
| Run/compare/sensitivity routes, OpenAPI entries and the `ManualImpls` trait (from `firm_api.rosetta`) | Function implementations in the write-once `functions/manual.rs` |
| SvelteKit CRUD UI; CLI with CRUD and analysis commands (from `cli.ifml`) | Explorer pages, `firm-wasm` |
| Playwright CRUD specs, seed data, ops testkit | Demo-flow e2e spec, golden and property tests, Kani proofs |

Principles (#3 §8):

- an explicit domain model, authored in Pherolang
- a graph representation
- a deterministic, pure engine (no I/O, no clock, no randomness); storage
  comes from the generated layer
- temporal modelling
- explainability
- jurisdiction awareness with pluggable rules, NZ first
- formal verification of the distribution invariants
- ACTUS as the main integration, with FIBO informing the model
- generate the boilerplate, hand-write the financial logic

## Working with the model

1. Edit the model sources:
   - `model/<domain>/`: one folder per codegraph domain, each with its own
     Postgres schema, API prefix (`/api/v1/<domain>`) and UI section.
     `model/core/` holds shared datatypes and the ISO 3166-1 and ISO 4217
     codelists, `model/entities/` legal entities and group structure,
     `model/obligations/` financial obligations, capital instruments and
     their holdings, `model/collateral/` assets and valuations,
     `model/security_interests/` security interests, and
     `model/credit_support/` guarantees and credit support,
     `model/priority/` priority arrangements and intercreditor agreements,
     and `model/structures/` the financial structures (analysis
     workspaces) every other record belongs to; further domains get their
     own folders. Domain names must not
     clash with modules codegraph generates for itself (`common`,
     `security`; ADR-008).
     - `<domain>.mox`: classes, enums, relationships. A package is one file,
       and `contains` stays within a package; cross-domain links are
       `refers`.
     - `<domain>.ddd`: aggregates, repositories, invariants
   - `model/firm_api.rosetta`: analysis endpoints as `func`s, bound in
     `domains.toml` with `implementation = "manual"`, `exposure = "http"`
   - `cli.ifml`: CLI commands whose `on run` action names a function
2. Run `just generate` to rebuild `generated/`.
3. Hand-written code lives in two places:
   - the `crates/firm-*` crates, reached through `extra_dependencies`
   - codegraph's write-once files (`functions/manual.rs`,
     `functions/provide.rs`, and `api/*/handwritten_routes.rs` if ever
     needed). codegraph never overwrites these, and they are the only
     versioned files under the otherwise gitignored `generated/`.
4. Never edit anything else under `generated/`. Template shadowing
   (`--template-dir`) is a last resort.
5. CI regenerates and fails on drift. Pin codegraph at `36b1239` or later.

## Milestones

### M0 — Foundations & architecture

Answer the eight architect questions from #3 §10 as ADRs, record the
codegraph adoption, and scaffold FIRM as a codegraph consumer project.

- ADR-001 Standards reuse (FIBO, Basel CRE22, ACTUS concept mapping)
- ADR-002 Canonical domain model in Pherolang (`.mox`/`.ddd`)
- ADR-003 Runtime graph over the generated domain types
- ADR-004 Waterfall representation and execution
- ADR-005 Jurisdiction rulesets
- ADR-006 ACTUS integration boundary (terms stored as `Json` on the obligation)
- ADR-007 Verification strategy and invariant catalogue
- ADR-008 Adopting codegraph and Pherolang: what is generated and what is
  hand-written, version pins, layout, the rule against editing generated
  code, and the drift check
- `codegraph init firm` (mox-first): the `firm-graph` wrapper, config files,
  `ops/testkit`, and hand-written crate skeletons (`firm-model`,
  `firm-engine`, `firm-rules`, `firm-analytics`, `firm-actus`, `firm-wasm`)
- CI covering generate, drift check, fmt, clippy, build, tests and
  cargo-deny

**Exit:** the ADRs are accepted, `codegraph doctor` passes and CI is green.

### M1 — Financial structure model (Pherolang + generated domain layer)

- `.mox` packages: entities and ownership, obligations and holdings, assets
  and valuations (market vs liquidation), security interests (many-to-many),
  guarantees and credit support, contextual priority arrangements and
  intercreditor agreements, provenance on every fact, effective dates
- A `.ddd` design: the `FinancialStructure` aggregate, repositories with
  typed queries, invariants, error vocabulary
- Full-stack generation green: migrations on Postgres, CRUD API/UI/CLI for
  every class, `testkit api`
- Hand-written `firm-model`: the bridge to the engine graph, `as_of(date)`,
  derived claims, structural validation (cycles, priority conflicts)
- Canonical fixtures as both seed data and engine JSON: #1 §4, #3 §3
  Business A/B, #3 §7 issuer

**Exit:** the fixtures load through the generated app and the bridge,
validate, and take snapshots.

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

- Run results modelled as entities (`RecoveryRun` with creditor and
  obligation recoveries, `SensitivityRun`), so runs are stored and browsable
- Run/compare/sensitivity as manual HTTP functions. The routes and OpenAPI
  are generated; the implementations go in the write-once `manual.rs`.
- CLI: generated CRUD plus the `analysis run|compare|sensitivity` commands,
  generated from `cli.ifml`
- `firm-wasm` for instant re-runs in the browser
- Explorer pages added to the generated SvelteKit app:
  - a structure graph
  - a waterfall chart
  - assumption controls
  - trace drill-down
  - provenance badges
- The generated Playwright CRUD specs plus a hand-written demo-flow spec

**Exit:** all interfaces give identical results, and the e2e suites are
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
- Monitoring feeds for the exchange (generated domain events)
- Exposing FIRM to exchange participants (accountants, banks, fund managers)
