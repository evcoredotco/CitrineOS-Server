#!/usr/bin/env bash
#
# Applies the patches in patches/citrineos-core/ to the citrineos-core
# submodule. Each patch fixes a CitrineOS defect that is reported upstream;
# remove a patch when the submodule moves to a release that has the fix.
#
# The script is idempotent: a patch that is already applied is skipped.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CORE="$ROOT/citrineos-core"

shopt -s nullglob
for patch in "$ROOT"/patches/citrineos-core/*.patch; do
	name="$(basename "$patch")"
	if git -C "$CORE" apply --reverse --check "$patch" 2>/dev/null; then
		echo "already applied: $name"
	else
		git -C "$CORE" apply "$patch"
		echo "applied: $name"
	fi
done
