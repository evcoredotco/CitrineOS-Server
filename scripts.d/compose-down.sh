#!/usr/bin/env bash
# Stops CitrineOS.
set -euo pipefail
"$(dirname "$0")/compose.sh" --profile ui --profile ocpi down
