#!/bin/bash
# Verify the public patch chain against an existing, licensed VIctory source pin.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
source "$ROOT/scripts/graphics-v5-common.sh"
[ "$#" -eq 1 ] || fail "Usage: bash scripts/check-wave15-source.sh /path/to/VIctory-source"
src=$(cd "$1" && pwd -P)
objects=$(git -C "$src" rev-parse --path-format=absolute --git-path objects)
git -C "$src" cat-file -e "$PIN^{commit}"

# Git applies to a private index and object store, even if the existing
# checkout contains a different patch chain or local edits.
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir -p "$scratch/objects/info"
printf '%s\n' "$objects" > "$scratch/objects/info/alternates"
export GIT_INDEX_FILE="$scratch/index"
export GIT_OBJECT_DIRECTORY="$scratch/objects"
git -C "$src" read-tree "$PIN"

select_runtime_profile 1 0 1 1
for patch in $PATCHES \
    docs/graphics-wave15.1.7-gpu-command-batches.patch \
    docs/graphics-wave15.1.8-sparse-heap-ranges.patch \
    docs/graphics-wave15.1.10-bvh-preflight.patch \
    docs/graphics-wave15.1.11-bvh-readback-coverage.patch \
    docs/graphics-wave15.1.10-bvh-synthetic-fixtures.patch; do
    git -C "$src" apply --cached --whitespace=error "$ROOT/$patch"
done
printf 'Wave 15.1 patch chain verified on %s\n' "$PIN"
