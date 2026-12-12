---
key: m1-provenance
issue: 28
title: Model provenance on every fact (verified / attested / valuation / assumption)
milestone: M1 — Financial structure model
labels: type:task,area:model
parent: f-m1
---
## Context

FIRM must distinguish verified information, accountant-attested information, third-party valuations and model assumptions; attestation is not verification or a rating (#3 §6).

## Scope

- `provenance` package: `ProvenanceKind` enum + `Provenance` value object (source, attestor, date) embedded on every class
- Bridge carries provenance into the engine graph so traces can report it
- Summary query: which inputs of a result are assumptions

## Acceptance criteria

- [ ] Model compiles and `just generate` succeeds
- [ ] Generated DDL, DTOs, CRUD endpoints, UI pages and CLI commands exist for the new classes
- [ ] The area's examples round-trip through the generated API (testkit / hurl)
- [ ] Every value in the canonical fixtures has provenance
- [ ] Missing provenance is a validation error

## Depends on

- {{m1-entities}}

## References

- #3 §6, §7 step 1

Part of {{f-m1}} · Epic {{epic}}
