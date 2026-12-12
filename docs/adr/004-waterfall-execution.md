# ADR-004: Waterfall representation and execution model

- **Status:** accepted
- **Date:** 2026-12-12
- **Issue:** #15

## Context

A recovery waterfall decides who gets what when an obligor defaults (#1
§4, #3 §4.3). #3 §10 Q4 asks how waterfalls should be represented and
executed: as data, as Rust code, or in a dedicated language. Whatever we
pick has to:

- be deterministic and pure, so the library, CLI, HTTP API and browser
  give identical results (#3 §8);
- conserve value exactly: every dollar realised ends up with a creditor,
  in costs or in the residual, with nothing lost to rounding;
- vary by jurisdiction and proceeding without forking the engine (ADR-005);
- explain every figure back to obligations, assets, priority arrangements
  and assumptions (#39).

## Decision

### 1. Data first; a DSL is deferred

A waterfall is **data executed by a fixed pipeline**, not code and not
(yet) a language. The engine (`firm-engine`) runs one pipeline whose
stages are fixed in Rust. What varies is data:

- the structure (from `firm-model`: obligations, assets, security
  interests, guarantees, resolved priority classes);
- the scenario (#41: default date, valuation basis, haircuts, costs,
  recovery period);
- the jurisdiction ruleset (ADR-005, `firm-rules`): which statutory
  classes exist, what is preferential, how floating charges rank, which
  deductions are permitted.

Each is a plain serde type. A waterfall DSL stays on the post-v0.1 list:
it should compile down to the same data once real use shows which
variations matter.

### 2. The pipeline

```
 default event ──► acceleration ──► claims at the default date (EAD)
                                              │
 assets ──► realisation: value on the scenario basis − costs, after the
            recovery period ──► net proceeds per asset
                                              │
            ┌─────────────── per collateral pool ───────────────┐
            │ secured claims grouped into ranking classes (#26) │
            │ paid class by class, pro-rata within a class,     │
            │ each capped at min(claim, maximum secured amount) │
            └───────┬──────────────────────────────┬────────────┘
                    │ surplus                       │ unpaid balance
                    ▼                               ▼
 unencumbered assets ──► general estate ◄── deficiency claims
                              │
          ┌───────────────────┴───────────────────────────┐
          │ 1. costs of the proceeding (permitted          │
          │    deductions, from the ruleset)               │
          │ 2. preferential claims (statutory, ruleset)    │
          │ 3. floating-charge holders, where the ruleset  │
          │    ranks them after preferential claims        │
          │ 4. unsecured: trade, deficiency, guarantee     │
          │    claims, pari passu                          │
          │ 5. subordinated (contractual and statutory)    │
          │ 6. equity: preferred, then ordinary            │
          └───────────────────┬───────────────────────────┘
                              ▼
               intercreditor turnover (#37), then the result
```

- **Default and acceleration (#31).** A default event crystallises claims
  at the default date: principal outstanding plus accrued interest, with
  accelerated obligations falling due at once. For ACTUS obligations the
  exposure at default comes from `actus-rs` (#47).
- **Realisation (#32).** Each asset realises its value on the scenario's
  basis (market, orderly liquidation or forced sale, from
  `firm.collateral`), less realisation costs, after the recovery period.
  Discounting for time is a scenario choice.
- **Collateral pools (#34).** A pool is the proceeds of one asset, or of
  the assets an all-assets security covers. The secured claims on a pool
  are grouped into ranking classes by the priority resolution of #26, then
  distributed with `by_class`. An interest over several pools is paid
  pool by pool in a fixed order (ascending asset id); what it receives in
  one pool reduces its entitlement in the next. Marshalling is out of
  scope for v0.1 and the trace says when it could have mattered.
- **Deficiency (#35).** A secured claim's unpaid balance becomes an
  unsecured claim in the obligor's general estate. An enforceable security
  interest's claim always equals its secured recovery plus its deficiency.
- **General estate (#35).** Unencumbered assets plus pool surpluses are
  distributed through the classes the ruleset defines, in order, pro-rata
  within each class. Equity receives only what is left once every class of
  creditor is paid in full.
- **Guarantees (#36).** A guarantee gives the beneficiary a claim against
  the guarantor's estate for the guaranteed shortfall, capped at the
  guarantee's cap. Estates are solved in dependency order; circular
  guarantees are resolved by iterating to a fixed point, and #36 decides
  the stopping rule.
- **Intercreditor turnover (#37).** Applied after the statutory
  distribution: what a contractually subordinated creditor receives is
  turned over to the senior beneficiary until the senior claim is paid.

### 3. The primitives

Every stage is built from four functions in `firm_engine::distribute`
(#33):

| Primitive | Semantics |
|---|---|
| `sequential(available, claims)` | Pay each claim in full, in order, until the money runs out. |
| `pro_rata(available, claims)` | Share among equal-ranking claims in proportion to their entitlements. If the money covers them all, pay them all. |
| `by_class(available, classes)` | Pay ranking classes in order, pro-rata within each class. `sequential` is `by_class` with one claim per class; `pro_rata` is one class. |
| `cap(entitlement, limit)` | The smaller of the two; a negative limit gives zero. |

Each returns one payment per claim (entitlement, paid, shortfall) and the
**residual**: what is left once every claim is paid in full. The residual
is never discarded; the stage that called the primitive passes it on.

### 4. The rounding rule

Money is divided in **whole minor units** of the currency: `scale` is the
ISO 4217 minor-unit exponent (2 for USD and NZD, 0 for JPY).

1. Every input amount must already be a whole number of minor units.
   Anything finer is an error, never rounded silently.
2. Internally amounts are converted to integers of minor units (`u128`),
   so all arithmetic is exact.
3. When the money does not cover a class, each claim first gets
   `floor(available × entitlement / total)`.
4. The units left over, `available − Σ floor shares`, are fewer than the
   number of claims. They go one each to the claims with the largest
   fractional remainders (the largest remainder, or Hamilton, method).
5. Ties are broken by claim key, smallest first, so the result does not
   depend on the order the claims are listed in.

Consequences, which ADR-007 lists as invariants:

- distributions plus residual equal the amount available, exactly;
- no claim receives more than its entitlement (a claim chosen in step 4
  has a non-zero remainder, so its floor share was below its entitlement);
- each payment is within one minor unit of the exact share;
- more money never pays a claim less, except by the one minor unit that
  rounding can move. (No apportionment method is both exact to within one
  unit and strictly monotone; Balinski and Young, 1982. We prefer the
  quota property.)

Amounts above about 2^64 minor units each could overflow an intermediate
product; the primitives report that as an error instead of panicking.

### 5. The explanation trace

Every stage appends steps to a trace (#39). A step records the stage, the
pool or estate, the ranking class, the primitive used, the amount
available before the step, each recipient's entitlement and payment, the
units moved by rounding, and references to the inputs it used (obligation,
asset, security interest, priority arrangement, scenario assumption) with
their provenance (#28). A result figure can be explained by filtering the
trace by recipient. The trace is data, serialised with the result, so
every interface shows the same explanation.

## Consequences

- The engine is one pipeline with stages that can be tested on their own,
  plus golden tests for whole structures (#1 §4, #3 §7).
- Jurisdictions differ only in ruleset data and in a small number of
  trait hooks (ADR-005), not in forks of the pipeline.
- The primitives are small, integer-based and pure, so they can be proved
  correct with bounded model checking (ADR-007).
- Waterfalls that do not fit the pipeline (securitisation tranching,
  netting) need new stages. They are post-v0.1.
- Marshalling between pools and the stopping rule for circular guarantees
  are deferred and recorded in #34 and #36.

## Alternatives considered

- **A Rust builder API per waterfall.** Flexible, but every structure
  becomes code, results are hard to store and compare, and the explorer
  could not show or change the waterfall.
- **A DSL now.** Attractive (#1 §4), but designing a language before the
  stages are understood would freeze the wrong abstractions. Data first
  keeps the option open: a DSL can compile to the same data.
- **Rounding each share half-even and putting the error on the last
  claim.** Conserves, but depends on listing order and can push the last
  claim above its entitlement.
- **Divisor methods (D'Hondt, Sainte-Laguë).** Strictly monotone, but a
  payment can miss its exact share by more than one unit.
