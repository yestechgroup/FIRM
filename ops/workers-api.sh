#!/usr/bin/env bash
# API contract tests against the Cloudflare Workers topology, run natively.
#
# Mirrors codegraph-ops' `testkit workers` suite (build -> boot the domain
# workers + gateway -> hurl through the gateway) without its Supabase CLI
# stack: it expects a plain Supabase Postgres image with the generated
# migrations already applied (`ops/migrate.sh`), so it runs the same in CI
# and locally.
#
# Each domain worker's `native` feature builds a plain axum binary over a
# deadpool client; the gateway forwards /api/v1/<domain>/... to the upstream
# named by GATEWAY_UPSTREAM_<DOMAIN>, exactly as the deployed gateway uses
# its service bindings.
#
# Usage: ops/workers-api.sh [--skip-build] [hurl files...]
# Env:   DATABASE_URL (default postgres://postgres:postgres@localhost:5432/postgres)
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

db_url="${DATABASE_URL:-postgres://postgres:postgres@localhost:5432/postgres}"
gateway_port="${GATEWAY_PORT:-8787}"
base_port="${WORKER_BASE_PORT:-3001}"
target_dir="${CARGO_TARGET_DIR:-$root/target}"
log_dir="${LOG_DIR:-$root/target/workers-api}"
org_id="00000000-0000-0000-0000-000000000001"
jwt_secret="super-secret-jwt-token-with-at-least-32-characters-long"

# Domain worker binaries (firm-<worker_name suffix>) and their gateway
# binding names (the uppercased domain).
workers=(
  "collateral:COLLATERAL"
  "core:CORE"
  "credit-support:CREDIT_SUPPORT"
  "entities:ENTITIES"
  "obligations:OBLIGATIONS"
  "priority:PRIORITY"
  "security-interests:SECURITY_INTERESTS"
  "structures:STRUCTURES"
)

skip_build=0
if [[ "${1:-}" == "--skip-build" ]]; then
  skip_build=1
  shift
fi
hurl_files=("$@")
if [[ ${#hurl_files[@]} -eq 0 ]]; then
  hurl_files=(hurl/*.hurl)
fi

mkdir -p "$log_dir"

if [[ $skip_build -eq 0 ]]; then
  echo "==> Building workers workspace (native)"
  CORNUCOPIA_DATABASE_URL="$db_url" CARGO_TARGET_DIR="$target_dir" \
    cargo build --manifest-path generated/workers/Cargo.toml --workspace --bins
fi
bin_dir="$target_dir/debug"

pids=()
cleanup() {
  for pid in "${pids[@]}"; do kill "$pid" 2>/dev/null || true; done
  wait 2>/dev/null || true
}
trap cleanup EXIT

wait_for() {
  local url="$1" name="$2"
  for _ in $(seq 1 60); do
    if curl -fsS -o /dev/null "$url"; then return 0; fi
    sleep 0.5
  done
  echo "error: $name did not become ready at $url" >&2
  tail -20 "$log_dir/$name.log" >&2 || true
  return 1
}

echo "==> Booting domain workers"
gateway_env=()
i=0
for entry in "${workers[@]}"; do
  name="${entry%%:*}"
  binding="${entry##*:}"
  port=$((base_port + i))
  DATABASE_URL="$db_url" SUPABASE_JWT_SECRET="$jwt_secret" BIND_ADDR="127.0.0.1:$port" \
    "$bin_dir/firm-$name" >"$log_dir/$name.log" 2>&1 &
  pids+=($!)
  gateway_env+=("GATEWAY_UPSTREAM_$binding=http://127.0.0.1:$port")
  echo "    firm-$name -> 127.0.0.1:$port"
  i=$((i + 1))
done
i=0
for entry in "${workers[@]}"; do
  wait_for "http://127.0.0.1:$((base_port + i))/health" "${entry%%:*}"
  i=$((i + 1))
done

echo "==> Booting gateway on 127.0.0.1:$gateway_port"
env "${gateway_env[@]}" BIND_ADDR="127.0.0.1:$gateway_port" \
  "$bin_dir/firm-gateway" >"$log_dir/gateway.log" 2>&1 &
pids+=($!)
wait_for "http://127.0.0.1:$gateway_port/health" gateway
curl -fsS "http://127.0.0.1:$gateway_port/health/all"
echo

echo "==> Provisioning API key"
api_key="$(psql "$db_url" -Atqc \
  "SELECT public.create_api_key('$org_id'::uuid, 'workers-api', '[{\"entity_type\":\"*\",\"entity_id\":\"*\",\"action\":\"*\"}]'::jsonb)->>'key';")"
if [[ -z "$api_key" ]]; then
  echo "error: could not provision an API key" >&2
  exit 1
fi

echo "==> hurl through the gateway"
hurl --test --jobs 1 \
  --variable "base_url=http://127.0.0.1:$gateway_port" \
  --variable "api_key=$api_key" \
  --report-junit "$log_dir/hurl-junit.xml" \
  "${hurl_files[@]}"
