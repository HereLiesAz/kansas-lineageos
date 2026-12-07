#!/usr/bin/env bash
# Full install for Moto G 2025 (kansas, XT2513-1, MT6835), both slots, from Linux or WSL-with-USB.
# Ends in TWRP so you can flash GApps; then reboot to system (slot A).
#   ./flash.sh --firmware <official firmware zip|dir> [--tools <host bin dir>] [--work <dir>] [--yes]
# Run from the unzipped release folder. Phone: USB debugging on (Android) or in the bootloader.
# Needs adb fastboot unzip sha256sum simg2img img2simg lpunpack lpmake (see build-super.sh).
# Always erased: userdata metadata debug_token frp. Never written: lk md1img preloader gpt efuse
# nvdata nvcfg nvram protect1 protect2 persist proinfo prodpersist seccfg expdb tzapp_b.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
FW=; TOOLS=; WORK=$HERE/fw-work; YES=0
while [ $# -gt 0 ]; do case "$1" in
  --firmware) FW=$2; shift 2;; --tools) TOOLS=$2; shift 2;;
  --work) WORK=$2; shift 2;; --yes) YES=1; shift;;
  *) echo "unknown arg $1" >&2; exit 2;; esac; done
[ -n "$FW" ] || { echo "usage: $0 --firmware <zip|dir> [--tools <dir>] [--work <dir>] [--yes]" >&2; exit 2; }
[ -z "$TOOLS" ] || PATH=$TOOLS:$PATH
for t in adb fastboot; do command -v "$t" >/dev/null || { echo "missing tool: $t" >&2; exit 1; }; done
TW=$HERE/twrp_vendor_boot.img
[ -f "$TW" ] || TW=$HERE/../../device/motorola/kansas/prebuilts/twrp_vendor_boot.img
[ -f "$TW" ] || { echo "twrp_vendor_boot.img not found next to this script" >&2; exit 1; }
PHYS="tee mcupm pi_img sspm dtbo logo spmfw scp vbmeta_system dpm gz mcf_ota vcp connsys_bt connsys_gnss connsys_wifi boot"

echo "ERASES all user data, FRP and the Google account lock. Flashes both slots."
echo "Keeps lk, modem (md1img), IMEI/calibration/persist and bootloader-unlock state."
echo "Boot slot A afterwards."
if [ $YES = 0 ]; then read -r -n1 -p "Continue? (y/n) " a; echo; [ "${a,,}" = y ] || exit 1; fi

"$HERE/build-super.sh" --firmware "$FW" --release "$HERE" --work "$WORK" ${TOOLS:+--tools "$TOOLS"}
if [ -d "$FW" ]; then FWD=$FW; else FWD=$WORK/fw; fi

if adb get-state >/dev/null 2>&1; then adb reboot bootloader; sleep 8; fi
fastboot getvar product 2>&1 | grep -qi 'product' || { echo "no fastboot device" >&2; exit 1; }
for s in a b; do
  for p in $PHYS; do [ -f "$FWD/$p.img" ] && fastboot flash ${p}_$s "$FWD/$p.img"; done
  fastboot flash vendor_boot_$s "$TW"
  fastboot flash init_boot_$s "$HERE/init_boot.img"
  fastboot --disable-verity --disable-verification flash vbmeta_$s "$FWD/vbmeta.img"
done
fastboot flash super "$WORK/super.img"
for p in userdata metadata debug_token frp; do fastboot erase $p || echo "note: erase $p failed (frp is cleared in TWRP)"; done
fastboot set_active a
fastboot reboot recovery

adb wait-for-recovery
adb push "$HERE/twrp-phase.device.sh" /tmp/twrp-phase.sh
adb shell sh /tmp/twrp-phase.sh | tee "$WORK/twrp-phase.log"
grep -q TWRP-PHASE-OK "$WORK/twrp-phase.log" || { echo "TWRP phase failed, see above" >&2; exit 1; }
adb reboot recovery
adb wait-for-recovery
echo "DONE. Phone is in TWRP (slot A). Flash GApps now if you want them, then Reboot > System."