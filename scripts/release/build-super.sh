#!/usr/bin/env bash
# Builds one super.img for both slots: the firmware's own vendor, vendor_dlkm and system_dlkm plus
# this release's system, system_ext and product. Linux or WSL. Called by flash.sh and flash.bat.
# usage: build-super.sh --firmware <official zip|extracted dir> [--release <dir>] [--work <dir>] [--tools <dir>]
# Needs: unzip simg2img img2simg lpunpack lpmake sha256sum (from a LineageOS host build:
# out/host/linux-x86/bin; pass that folder as --tools, or put it on PATH).
# Writes <work>/super.img and, if the firmware was a zip, <work>/fw. An existing super.img that is
# newer than the three images is reused: delete it to force a rebuild (e.g. other firmware).
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
FW=; REL=$HERE; WORK=$HERE/fw-work; TOOLS=
while [ $# -gt 0 ]; do case "$1" in
  --firmware) FW=$2; shift 2;; --release) REL=$2; shift 2;;
  --work) WORK=$2; shift 2;; --tools) TOOLS=$2; shift 2;;
  *) echo "unknown arg $1" >&2; exit 2;; esac; done
[ -n "$FW" ] || { echo "usage: $0 --firmware <zip|dir> [--release <dir>] [--work <dir>] [--tools <dir>]" >&2; exit 2; }
[ -z "$TOOLS" ] || PATH=$TOOLS:$PATH
for t in unzip simg2img img2simg lpunpack lpmake sha256sum; do
  command -v "$t" >/dev/null || { echo "missing tool: $t (LineageOS host build: out/host/linux-x86/bin, see --tools)" >&2; exit 1; }; done
SUPER_SIZE=8355053568; GROUP_MAX=8352956416
mkdir -p "$WORK"

( cd "$REL" && sha256sum -c SHA256SUMS.txt )
for f in system system_ext product init_boot; do [ -f "$REL/$f.img" ] || { echo "missing $REL/$f.img" >&2; exit 1; }; done

if [ -d "$FW" ]; then FWD=$FW; else FWD=$WORK/fw; mkdir -p "$FWD"; unzip -o -q "$FW" -d "$FWD"; fi
grep -q 'kansas' "$FWD/flashfile.xml" || { echo "not a kansas firmware" >&2; exit 1; }
for f in vbmeta.img vendor_boot.img; do [ -f "$FWD/$f" ] || { echo "missing $f in firmware" >&2; exit 1; }; done

if [ -f "$WORK/super.img" ] && [ "$WORK/super.img" -nt "$REL/system.img" ] \
   && [ "$WORK/super.img" -nt "$REL/system_ext.img" ] && [ "$WORK/super.img" -nt "$REL/product.img" ]; then
  echo "reusing $WORK/super.img"; exit 0
fi

P=$WORK/parts; mkdir -p "$P"
simg2img $(ls "$FWD"/super.img_sparsechunk.* | sort -t. -k3 -n) "$WORK/super.stock.raw"
lpunpack "$WORK/super.stock.raw" "$P"
rm -f "$WORK/super.stock.raw"
rawsize() { m=$(od -An -tx4 -N4 "$1" | tr -d ' ')
  if [ "$m" = ed26ff3a ]; then bs=$(od -An -tu4 -j12 -N4 "$1"|tr -d ' '); bc=$(od -An -tu4 -j16 -N4 "$1"|tr -d ' '); echo $((bs*bc))
  else stat -c%s "$1"; fi; }
ARGS=(--metadata-size 65536 --metadata-slots 3 --super-name super --virtual-ab
      --device super:$SUPER_SIZE --group main_a:$GROUP_MAX --group main_b:$GROUP_MAX)
for s in a b; do
  for p in system system_ext product; do
    ARGS+=(--partition ${p}_$s:none:$(rawsize "$REL/$p.img"):main_$s --image ${p}_$s="$REL/$p.img"); done
  for p in vendor vendor_dlkm system_dlkm; do
    src=$P/${p}_a.img; [ -f "$src" ] || src=$P/$p.img
    [ -f "$src" ] || { echo "stock $p missing after unpack" >&2; exit 1; }
    ARGS+=(--partition ${p}_$s:none:$(rawsize "$src"):main_$s --image ${p}_$s="$src"); done
done
lpmake "${ARGS[@]}" --sparse --output "$WORK/super.img"
echo "built $WORK/super.img"