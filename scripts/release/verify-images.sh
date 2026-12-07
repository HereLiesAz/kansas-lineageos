#!/usr/bin/env bash
# Regression check: the images must keep the configured inode counts (see build-images.sh).
# usage: verify-images.sh <dir with system.img system_ext.img product.img> [sys_inodes se_inodes pr_inodes]
# The expected counts are the configured ones, not recomputed from the image.
set -euo pipefail
D=${1:?dir}; EXP_S=${2:-16384}; EXP_SE=${3:-8192}; EXP_PR=${4:-8192}
fail=0
for pair in "system:$EXP_S" "system_ext:$EXP_SE" "product:$EXP_PR"; do
  n=${pair%%:*}; want=${pair##*:}; raw=$(mktemp)
  simg2img "$D/$n.img" "$raw" 2>/dev/null || cp "$D/$n.img" "$raw"
  got=$(dumpe2fs -h "$raw" 2>/dev/null | awk -F: '/^Inode count/{gsub(/ /,"",$2);print $2}')
  free=$(dumpe2fs -h "$raw" 2>/dev/null | awk -F: '/^Free inodes/{gsub(/ /,"",$2);print $2}')
  rm -f "$raw"
  if [ "${got:-0}" -ge "$want" ]; then echo "OK   $n inodes=$got free=$free (want >= $want)"
  else echo "FAIL $n inodes=${got:-?} (want >= $want)" >&2; fail=1; fi
done
exit $fail