# Changelog

All notable changes to FIRM are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added
- Roadmap to v0.1 (`ROADMAP.md`, epic #4) and the script that keeps the
  GitHub issues in step with it (`scripts/roadmap/`).
- The repository scaffolded as a codegraph consumer project (#19): the
  `firm-graph` wrapper, model sources (`model/`, `cli.ifml`), codegraph
  configuration, the ops testkit, skeletons for the hand-written
  `crates/firm-*`, and CI.
- Legal entities and group structure in the model (#20): `LegalEntity`
  with an `EntityKind` codelist, and `Ownership` edges (parent, subsidiary,
  exact-decimal percentage, effective dates). An example group structure
  round-trips through the generated API in `hurl/10_group_structure.hurl`.
