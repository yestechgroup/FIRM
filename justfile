# FIRM — scaffolded by `codegraph init`, adapted for FIRM's model layout.
#
# Model sources (see ROADMAP.md, "Working with the model"):
#   model/<domain>/*.mox    one folder per domain (pherolang)
#   model/<domain>/*.ddd    application design, one per domain
#   model/firm_api.rosetta  analysis endpoints as manual HTTP functions
#   cli.ifml                CLI commands for those functions

# Every .mox package in every domain folder under model/.
mox_args := `for f in model/*/*.mox; do printf -- '--mox-files %s ' "$f"; done`
# One .ddd design per domain folder (each its own application; see
# model/structures/structures.ddd).
ddd_args := `for f in model/*/*.ddd; do printf -- '--ddd-files %s ' "$f"; done`
# The deployment model: Cloudflare Workers per domain plus a gateway
# (model/deploy/firm.deploy).
deploy_args := `for f in model/deploy/*.deploy; do printf -- '--deploy-files %s ' "$f"; done`
model_args := mox_args + ddd_args + deploy_args + "--rosetta-files model/firm_api.rosetta --ifml-files cli.ifml"

default: generate

# Regenerate generated/ from the model.
generate:
    cargo run --release -p firm-graph -- run {{model_args}} --config domains.toml --output generated

# Show entity/VO classification decisions.
classify:
    cargo run --release -p firm-graph -- classify {{mox_args}} --rosetta-files model/firm_api.rosetta --config domains.toml

# Validate project layout and configuration.
doctor:
    cargo run --release -p firm-graph -- doctor --config domains.toml {{model_args}}

# Build and test the hand-written crates.
test:
    cargo test --workspace --exclude firm-graph --exclude testkit

# Database the generated workers compile and run against: the
# cornucopia-queries build script prepares every generated query on it.
database_url := env_var_or_default("DATABASE_URL", "postgres://postgres:postgres@localhost:5432/postgres")
workers_manifest := "generated/workers/Cargo.toml"
export CARGO_TARGET_DIR := env_var_or_default("CARGO_TARGET_DIR", justfile_directory() / "target")

# Apply the generated migrations and db/*.sql to DATABASE_URL.
migrate:
    DATABASE_URL={{database_url}} ops/migrate.sh

# Compile-check the generated Workers (needs a migrated database):
# natively (local dev, the API tests) and for wasm32 (Cloudflare).
check-generated:
    CORNUCOPIA_DATABASE_URL={{database_url}} cargo check --manifest-path {{workers_manifest}} --workspace --all-targets
    CORNUCOPIA_DATABASE_URL={{database_url}} cargo check --manifest-path {{workers_manifest}} --workspace --lib --target wasm32-unknown-unknown --no-default-features --features cloudflare-worker

# API contract tests: boot the domain workers and the gateway natively,
# then run hurl/*.hurl through the gateway (needs a migrated database).
api *files="":
    DATABASE_URL={{database_url}} ops/workers-api.sh {{files}}

# codegraph-ops harness suites. Its `workers` suite needs the local
# Supabase CLI stack ([supabase] in codegraph-ops.toml).
testkit *args="":
    cargo run -p testkit -- --config codegraph-ops.toml {{args}}

# End-to-end: Supabase -> generate -> migrate -> build -> Playwright.
e2e *flags="":
    cargo run -p testkit -- --config codegraph-ops.toml e2e {{flags}}

# api then e2e.
full *flags="":
    cargo run -p testkit -- --config codegraph-ops.toml full {{flags}}

# Stop services and remove generated output.
clean:
    cargo run -p testkit -- --config codegraph-ops.toml clean
