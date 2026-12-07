#!/usr/bin/env bash
# Builds the release's system.img, system_ext.img and product.img from a finished LineageOS build
# (WSL/Linux). Run from anywhere; needs the Lineage tree and its host tools.
# usage: build-images.sh --tree <lineage tree> --out <dir> --init-boot <init_boot.img> [--product kansas]
# Why not plain `build_image`: after its first pass it shrinks the inode count to "used + 0.2 %",
# discarding BOARD_*IMAGE_EXTFS_INODE_COUNT. The result was 640 inodes in product, all used, so any
# file added from recovery (a GApps zip) failed with "No space left on device" at 233 MB free
# (12/06/2026). This builds with a copy of build_image.py that never goes below the configured
# count. The host `build_image` is a zipapp; the copy is run with python3 directly.
# Reserved free space per partition (bytes) can be overridden: S_RES, SE_RES, PR_RES.
set -euo pipefail
TREE=; OUT=; INIT=; DEV=kansas
while [ $# -gt 0 ]; do case "$1" in
  --tree) TREE=$2; shift 2;; --out) OUT=$2; shift 2;; --init-boot) INIT=$2; shift 2;;
  --product) DEV=$2; shift 2;; *) echo "unknown arg $1" >&2; exit 2;; esac; done
[ -n "$TREE" ] && [ -n "$OUT" ] && [ -f "$INIT" ] || { echo "usage: $0 --tree <dir> --out <dir> --init-boot <file>" >&2; exit 2; }
S_RES=${S_RES:-536870912}; SE_RES=${SE_RES:-134217728}; PR_RES=${PR_RES:-536870912}
S_INODES=${S_INODES:-16384}; SE_INODES=${SE_INODES:-8192}; PR_INODES=${PR_INODES:-8192}
P=$TREE/out/target/product/$DEV; I=$P/obj/PACKAGING
RT=$(mktemp -d); trap 'rm -rf "$RT"' EXIT
cp -r "$TREE/build/make/tools/releasetools" "$RT/rt"
python3 - "$RT/rt/build_image.py" <<'PY'
import sys
p = sys.argv[1]; t = open(p).read()
old = '        inodes += spare_inodes\n'
new = old + '        inodes = max(inodes, int(extfs_inode_count))\n'
assert t.count(old) == 1, "build_image.py changed: re-check the inode shrink"
t = t.replace(old, new).replace('datetime.UTC', 'datetime.timezone.utc')
open(p, 'w').write(t)
PY
mkdir -p "$OUT"; INFO=$(mktemp -d)
mk() { # name reserved inodes
  sed "s/^$1_reserved_size=.*/$1_reserved_size=$2/" "$I/$1_intermediates/$1_image_info.txt" > "$INFO/$1.txt"
  echo "$1_extfs_inode_count=$3" >> "$INFO/$1.txt"
  ( cd "$TREE" && PYTHONPATH="$RT/rt" python3 "$RT/rt/build_image.py" "$P/$1" "$INFO/$1.txt" "$OUT/$1.img" "$P" ) ; }
export PATH="$TREE/out/host/linux-x86/bin:$PATH"
mk system "$S_RES" "$S_INODES"; mk system_ext "$SE_RES" "$SE_INODES"; mk product "$PR_RES" "$PR_INODES"
cp "$INIT" "$OUT/init_boot.img"
rm -f "$OUT"/unsparse_*.img "$OUT"/*.raw
( cd "$OUT" && sha256sum system.img system_ext.img product.img init_boot.img > SHA256SUMS.txt && cat SHA256SUMS.txt )
"$(dirname "$0")/verify-images.sh" "$OUT" "$S_INODES" "$SE_INODES" "$PR_INODES"