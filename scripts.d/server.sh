#!/usr/bin/env bash
# Starts CitrineOS (OCPP server and operator UI) from the published images.
set -euo pipefail
"$(dirname "$0")/compose.sh" --profile ui up -d
