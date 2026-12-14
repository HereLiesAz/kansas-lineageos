#!/bin/bash
# Apply edits to repositories outside this one (the shared LineageOS or Evolution X tree).
# Idempotent. Edited by content, not by patch, because the two trees differ in context.
# Usage: scripts/apply-patches.sh <android_tree>
#
# These edits are lost by `repo sync`; rerun this after every sync.
set -euo pipefail
TREE=${1:?usage: apply-patches.sh <android_tree>}

# device/lineage/sepolicy: drop the duplicate camera aux packagelist context.
f="$TREE/device/lineage/sepolicy/common/private/property_contexts"
[ -f "$f" ] || { echo "missing $f" >&2; exit 1; }
if grep -q '^vendor\.camera\.aux\.packagelist[[:space:]]' "$f"; then
  sed -i '/^vendor\.camera\.aux\.packagelist[[:space:]]/d' "$f"
  echo "applied   sepolicy: duplicate camera aux packagelist removed"
else
  echo "already   sepolicy"
fi

# build/soong: allow the Motorola packages in the IMS boot jars.
f="$TREE/build/soong/scripts/check_boot_jars/package_allowed_list.txt"
[ -f "$f" ] || { echo "missing $f" >&2; exit 1; }
if grep -qF 'com\.motorola\.android\..*' "$f"; then
  echo "already   soong boot jar allow-list"
else
  [ -z "$(tail -c1 "$f")" ] || echo >> "$f"
  cat >> "$f" <<'EOF'
# kansas ims
com\.motorola\.android\.telephony
com\.motorola\.android\.internal\.telephony
com\.motorola\.android\..*
EOF
  echo "applied   soong boot jar allow-list"
fi
