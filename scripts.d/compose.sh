#!/usr/bin/env bash
# Runs docker compose for CitrineOS with the image tags pinned to the
# submodule release. Usage: scripts.d/compose.sh <docker compose args>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/citrineos-core"
exec docker compose -f docker-compose.yml -f "$ROOT/docker-compose.pin.yml" "$@"
