#!/usr/bin/env bash
# Full firmware + Lineage flash for Moto G 2025 (kansas, MT6835). Run with phone in bootloader (fastboot).
# usage: flash-firmware.sh --firmware <official zip|extracted dir> --release <dir> [--work <dir>] [--yes]
# Needs: fastboot unzip simg2img img2simg lpunpack lpmake
# Always erased: userdata metadata frp debug_token.
# Never touched: lk md1img preloader gpt efuse nvdata nvcfg nvram protect1 protect2 persist proinfo prodpersist seccfg expdb.
set -euo pipefail
FW=; REL=; WORK=; YES=0
while [ $# -gt 0 ]; do case "$1" in
  --firmware) FW=$2; shift 2;; --release) REL=$2; shift 2;;
  --work) WORK=$2; shift 2;; --yes) YES=1; shift;;
  *) echo "unknown arg $1" >&2; exit 2;; esac; done
[ -n "$FW" ] && [ -n "$REL" ] || { echo "usage: $0 --firmware <zip|dir> --release <dir> [--work <dir>] [--yes]" >&2; exit 2; }
for t in fastboot unzip simg2img img2simg lpunpack lpmake sha256sum; do
  command -v "$t" >/dev/null || { echo "missing tool: $t" >&2; exit 1; }; done
WORK=${WORK:-$(pwd)/fw-work}; mkdir -p "$WORK"; FWD=$WORK/fw; mkdir -p "$FWD"
SUPER_SIZE=8355053568; GROUP_MAX=8352956416
PHYS="tee mcupm pi_img sspm dtbo logo spmfw scp vbmeta_system dpm gz mcf_ota vcp connsys_bt connsys_gnss connsys_wifi boot"

( cd "$REL" && sha256sum -c SHA256SUMS.txt )
for f in system system_ext product init_boot; do [ -f "$REL/$f.img" ] || { echo "missing $REL/$f.img" >&2; exit 1; }; done

if [ -d "$FW" ]; then FWD=$FW; else unzip -o -q "$FW" -d "$FWD"; fi
grep -q 'kansas' "$FWD/flashfile.xml" || { echo "not a kansas firmware" >&2; exit 1; }
for f in vbmeta.img vendor_boot.img; do [ -f "$FWD/$f" ] || { echo "missing $f in firmware" >&2; exit 1; }; done
for f in $PHYS; do [ -f "$FWD/$f.img" ] || echo "note: $f.img not in firmware, skipped"; done

echo "ERASES all user data, FRP and the Google account lock. Flashes both slots."
echo "Keeps lk, modem (md1img), IMEI/calibration/persist and bootloader-unlock state."
[ $YES = 1 ] || { read -rp "Type YES: " a; [ "$a" = YES ] || exit 1; }

[ -f "$WORK/super.img" ] || {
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
}

fastboot getvar product 2>&1 | grep -qi 'product' || { echo "no fastboot device" >&2; exit 1; }
for s in a b; do
  for p in $PHYS; do [ -f "$FWD/$p.img" ] && fastboot flash ${p}_$s "$FWD/$p.img"; done
  VB=$(cd "$(dirname "$0")" && pwd)/../device/motorola/kansas/prebuilts/twrp_vendor_boot.img
  [ -f "$VB" ] || VB=$FWD/vendor_boot.img
  fastboot flash vendor_boot_$s "$VB"
  fastboot flash init_boot_$s "$REL/init_boot.img"
  fastboot --disable-verity --disable-verification flash vbmeta_$s "$FWD/vbmeta.img"
done
fastboot flash super "$WORK/super.img"
for p in userdata metadata frp debug_token; do fastboot erase $p || echo "note: erase $p failed"; done
fastboot set_active a
fastboot reboot