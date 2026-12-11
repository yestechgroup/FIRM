---
key: m1-provenance
title: Provenance on every fact (verified / attested / valuation / assumption)
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

FIRM must distinguish verified information, accountant-attested information, third-party valuations and model assumptions; attestation is not verification or a rating (#3 §6).

## Scope

- `Provenance` enum + source/attestor/date, attached to entities, values and relationships
- Provenance carried through to engine outputs (later consumed by the trace)
- Summary query: which inputs of a result are assumptions

## Acceptance criteria

- [ ] Every value in the canonical fixtures has provenance
- [ ] Missing provenance is a validation error

## Depends on

- {{m1-entities}}

## References

- #3 §6, §7 step 1

Part of {{f-m1}} · Epic {{epic}}
