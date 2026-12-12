# FIRM — Financial Insolvency & Recovery Model

FIRM is an executable model of an organisation's financial structure and of
what happens to its creditors when things go wrong: who owes whom, what
secures what, how claims rank, and how losses are distributed on default.

> ACTUS tells us how financial contracts behave. FIRM tells us how financial
> claims interact, what happens when financial obligations cannot be met, and
> how the resulting losses are distributed.

FIRM is not a credit-scoring engine. See issue #3 (product brief), issue #1
(concept) and [ROADMAP.md](ROADMAP.md) for where the project is heading.

## How the repository works

FIRM is model-driven. The entities are modelled in
[Pherolang](https://github.com/yestechgroup/pherolang), and
[codegraph](https://github.com/magick93/codegraph) generates the
boilerplate from that model: domain types, Postgres persistence, REST API,
CRUD UI, CLI, tests and the ops harness. The financial logic is
hand-written in pure Rust.

```
model/<domain>/         one folder per domain (pherolang)    ─┐
  core/                   shared datatypes, ISO 3166 / 4217     │
  entities/               legal entities and group structure    │
  obligations/            obligations, capital instruments      ├─ just generate ─► generated/
model/firm_api.rosetta  analysis endpoints (manual functions)   │
cli.ifml                CLI commands for those functions     ─┘
domains.toml, profiles.toml, extension-points.toml, codegraph-ops.toml
firm-graph/             codegen wrapper binary (run / classify / doctor)
crates/firm-*           hand-written crates (model bridge, engine, rules, analytics, ACTUS, wasm)
ops/testkit/            codegraph-ops test harness
packages/               UI component packages used by the generated SvelteKit app
docs/adr/               architecture decision records
```

`generated/` is rebuilt from the model and is not committed. The only
exceptions are the write-once files that codegraph never overwrites
(`functions/manual.rs`, `functions/provide.rs`), where the analysis
endpoint implementations live.

## Quick start

Prerequisites:
- the Rust toolchain from `rust-toolchain.toml`
- [`just`](https://github.com/casey/just)
- a Supabase Postgres (`public.ecr.aws/supabase/postgres:17.6.1.132`) and
  `psql`, plus `hurl` (for the api suite)
- for e2e: Docker with the Supabase CLI, pnpm and Playwright

FIRM deploys as Cloudflare Workers: one Worker per domain plus a gateway,
over Postgres through Hyperdrive (`model/deploy/firm.deploy`). The
generated Workers compile against a migrated database, because the
cornucopia query crate checks every query against it.

```sh
docker run -d --name firm-pg -p 5432:5432 -e POSTGRES_PASSWORD=postgres \
  public.ecr.aws/supabase/postgres:17.6.1.132
just generate          # model -> generated/ (generated/workers/<domain>/)
just migrate           # generated migrations + db/*.sql -> DATABASE_URL
just check-generated   # compile-check the Workers, native and wasm32
just test              # hand-written crates
just doctor            # validate the codegraph project configuration
just api               # boot the Workers and gateway natively, hurl through it
```

`DATABASE_URL` defaults to `postgres://postgres:postgres@localhost:5432/postgres`.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT
