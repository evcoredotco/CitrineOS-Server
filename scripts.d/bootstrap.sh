#!/usr/bin/env bash
# Checks that the tools the make targets need are installed. It fails when
# one is missing, so make stops before the step that needs it.
set -euo pipefail

missing=0

require() { # require <command> <install URL>
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Please install $1: $2" >&2
    missing=1
  fi
}

# setup needs Node.js and corepack. compose.sh checks for Docker, so that
# up-no-docker runs without it.
require node "https://nodejs.org"
require corepack "https://nodejs.org"

exit "$missing"
