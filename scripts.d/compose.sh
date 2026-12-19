#!/usr/bin/env bash
# Runs docker compose for CitrineOS with the image tags pinned to the
# submodule release. Usage: scripts.d/compose.sh <docker compose args>
set -euo pipefail
if ! command -v docker >/dev/null 2>&1; then
  echo "Please install docker: https://www.docker.com" >&2
  exit 1
fi
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/citrineos-core"
exec docker compose -f docker-compose.yml -f "$ROOT/docker-compose.pin.yml" "$@"
