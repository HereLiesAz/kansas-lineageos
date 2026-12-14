#!/bin/bash
# Apply patches that belong to repositories outside this one (the shared Lineage tree).
# Idempotent: a patch that is already applied is skipped.
# Usage: scripts/apply-patches.sh <lineage_tree>
#
# These edits are lost by `repo sync`; rerun this after every sync.
set -euo pipefail
TREE=${1:?usage: apply-patches.sh <lineage_tree>}
HERE=$(cd "$(dirname "$0")/.." && pwd)
apply() {  # <repo dir relative to tree> <patch file>
  local dir="$TREE/$1" p="$HERE/patches/$2"
  if git -C "$dir" apply --check "$p" 2>/dev/null; then
    git -C "$dir" apply "$p" && echo "applied   $2"
  elif git -C "$dir" apply --check -R "$p" 2>/dev/null; then
    echo "already   $2"
  else
    echo "CONFLICT  $2 (does not apply forwards or backwards in $1)"; return 1
  fi
}
apply device/lineage/sepolicy device_lineage_sepolicy-drop-duplicate-camera-aux-packagelist.patch
apply build/soong build_soong-allow-kansas-ims-boot-jar-packages.patch
