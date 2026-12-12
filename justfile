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
model_args := mox_args + ddd_args + "--rosetta-files model/firm_api.rosetta --ifml-files cli.ifml"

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

# Compile-check the generated app.
check-generated:
    cargo check --manifest-path generated/Cargo.toml

# API integration tests (preflight, migrate, hurl, curl smoke, RLS).
api *flags="":
    cargo run -p testkit -- --config codegraph-ops.toml api {{flags}}

# End-to-end: Supabase -> generate -> migrate -> build -> Playwright.
e2e *flags="":
    cargo run -p testkit -- --config codegraph-ops.toml e2e {{flags}}

# api then e2e.
full *flags="":
    cargo run -p testkit -- --config codegraph-ops.toml full {{flags}}

# Stop services and remove generated output.
clean:
    cargo run -p testkit -- --config codegraph-ops.toml clean
