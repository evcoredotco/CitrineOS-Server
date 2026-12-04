#!/usr/bin/env bash
# Installs the CitrineOS dependencies for a run without Docker.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/citrineos-core"
if [ ! -d node_modules ]; then
	corepack enable
	pnpm install --frozen-lockfile
fi
