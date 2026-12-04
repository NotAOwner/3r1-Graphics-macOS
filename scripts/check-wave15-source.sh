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

select_runtime_profile 1 0 1
for patch in $PATCHES \
    docs/graphics-wave15.1.1-descriptor-jobs.patch \
    docs/graphics-wave15.1.2-pipeline-misses.patch \
    docs/graphics-wave15.1.3-ordered-batching.patch \
    docs/graphics-wave15.1.4-descriptor-generation.patch \
    docs/graphics-wave15.1.5-hardware-fixtures.patch \
    docs/graphics-wave15.1.6-staged-descriptor-readback.patch; do
    git -C "$src" apply --cached --whitespace=error "$ROOT/$patch"
done
printf 'Wave 15.1 patch chain verified on %s\n' "$PIN"
