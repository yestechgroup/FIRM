# ADR-007: Verification strategy and financial invariants

- **Status:** accepted
- **Date:** 2026-12-12
- **Issue:** #18

## Context

FIRM's results are only worth something if they can be trusted: a
recovery figure that loses a dollar to rounding, or pays a junior creditor
ahead of a senior one, is worse than no figure. #3 §8.7 asks for formal
verification of the distribution invariants, and #3 §10 Q7 asks which
invariants, with which tools. #1 §4 lists candidate properties and
suggests Creusot; actus-rs, FIRM's sibling project, uses Kani and property
tests.

## Decision

### The invariant catalogue

Each invariant has an id that tests, proofs and runtime checks cite.

| Id | Invariant | Scope |
|---|---|---|
| INV-001 | **Conservation.** Distributions plus residual equal the amount available, exactly. | every primitive and stage |
| INV-002 | **No over-distribution.** Distributions never exceed the amount available. | every primitive and stage |
| INV-003 | **Entitlement cap.** No claim is paid more than its entitlement (claim, capped by any maximum secured amount or guarantee cap). | every primitive and stage |
| INV-004 | **Absolute priority.** No claim in a ranking class is paid while an enforceable claim in an earlier class is unpaid. | `sequential`, `by_class`, secured pools, general estate |
| INV-005 | **Quota.** Each pro-rata payment is within one minor unit of its exact share. | `pro_rata`, `by_class` |
| INV-006 | **Non-negativity.** No payment, residual or loss is negative. | everywhere |
| INV-007 | **Determinism.** The same inputs give the same result, whatever order the claims are listed in. | everywhere |
| INV-008 | **Single use of collateral.** Each asset's proceeds are distributed once, in one pool. | realisation, secured pools |
| INV-009 | **Deficiency.** A secured claim equals its secured recovery plus its deficiency claim. | secured pools, general estate |
| INV-010 | **Global conservation.** Creditor recoveries plus permitted deductions plus the residual to equity equal the total net proceeds realised. | whole run |
| INV-011 | **Recovery and loss.** For each creditor and each obligation, recovery plus loss equals the claim at default. | whole run |
| INV-012 | **Monotonicity.** More proceeds never pay a claim less, except by the one minor unit pro-rata rounding can move (ADR-004 §4). | primitives, whole run |
| INV-013 | **Equity last.** Equity receives nothing while a creditor class is unpaid. | general estate |

INV-001 to INV-007 and INV-012 are properties of the primitives and are
enforced from #33. INV-008 to INV-011 and INV-013 are properties of the
pipeline and arrive with the stages that create them (#32, #34, #35, #40).

### Where each invariant is enforced

| Mechanism | What it covers |
|---|---|
| **Types** | Money is `Decimal`, never a float. The primitives compute in integer minor units, so INV-001 holds by construction. Errors are values (`thiserror`); there are no panics on any input. |
| **Runtime checks** | Inputs are validated before distribution: negative amounts, amounts finer than the minor unit, duplicate keys and overflow are errors. The pipeline checks INV-010 and INV-011 on every run and fails the run rather than return a figure that breaks them. |
| **Property tests (proptest)** | Every invariant in its scope, on random inputs including large amounts, empty and zero claims. One `proptest!` block per primitive or stage, naming the invariants it checks. |
| **Golden tests** | The canonical structures give the published figures exactly: #1 §4 (A 600k/0, B 50k/200k, C 0/300k), then #3 §3 Business A/B and the #3 §7 issuer. |
| **Kani proofs** | INV-001 to INV-005 for the integer core of the primitives, for every input up to a bound (three claims, amounts below 16 minor units). |

### Tooling: Kani now, Creusot later

**Kani** (bounded model checking) proves the primitives. It runs on
ordinary Rust with harnesses beside the code, needs no annotations in the
code itself, matches actus-rs, and fits a CI job.

To keep the proofs fast, the integer core in `firm_engine::units` is
generic over the integer type. The harnesses instantiate it at 8 bits (amounts below 16),
which is the same code the engine runs at 128 bits: the invariants do not
depend on the width, and every operation that could overflow is checked
and reported.

**Creusot** (deductive verification) could prove the primitives for all
sizes, not just up to a bound. It needs specification annotations and its
own toolchain; we revisit it once the primitives are stable, and it is not
a v0.1 requirement.

### CI

- The `rust` job runs the unit, property and golden tests (`just test`).
- A `kani` job runs `cargo kani -p firm-engine` on every pull request,
  with `model-checking/kani-github-action`. It is required: a failed
  proof fails the build.
- As stages arrive, each adds its property tests and, where its core is
  small enough, a Kani harness.

## Consequences

- Every primitive change is checked by proofs and property tests before
  merge.
- The integer core stays small and free of floating point and
  allocation-heavy code, which keeps it provable.
- Proofs are bounded, not complete. Property tests cover large values;
  Creusot can close the gap later.
- Pipeline invariants (INV-008 to INV-011, INV-013) are checked at runtime
  as well as in tests, so a bug shows up as an error, not as a wrong
  figure.

## Alternatives considered

- **Creusot only.** Proves more, but needs annotations throughout and a
  separate toolchain, and would slow the M2 schedule. Deferred, not
  rejected.
- **Property tests only.** Cheap and broad, but they sample; bounded proofs
  catch the corner cases (zero totals, ties, remainders) that sampling
  misses.
- **Prusti or Verus.** Capable, but less used in this ecosystem than Kani
  and Creusot, and not used by actus-rs.
