#!/usr/bin/env bash
# Starts the CitrineOS OCPP server without Docker. It needs PostgreSQL and
# RabbitMQ on localhost, as in the CitrineOS README.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/citrineos-core"
pnpm run build
cd apps/ocpp-server
pnpm run start
