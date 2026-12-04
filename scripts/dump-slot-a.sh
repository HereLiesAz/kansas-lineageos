#!/usr/bin/env bash
# Dump YOUR OWN slot A from the phone over adb. Needed by flash-general: slot B has no
# working firmware of its own, so it gets a copy of slot A's. Phone in TWRP (adb root) or
# running Android with root (su). Never use a dump taken from another phone.
#
#   ./dump-slot-a.sh <output folder>
#
# Reads only. Keep the folder: it is also your backup of slot A's firmware. Never commit it:
# nvram, nvdata, nvcfg, persist, proinfo and protect* are NOT dumped here, but boot, vbmeta
# and the modem still identify your phone.
set -euo pipefail
OUT="${1:-}"; [ -n "$OUT" ] || { echo "usage: $0 <output folder>" >&2; exit 2; }
mkdir -p "$OUT"

if adb shell id 2>/dev/null | grep -q 'uid=0'; then SU=""; else SU="su -c"; fi
adb shell "$SU true" >/dev/null 2>&1 || { echo "ERROR: no root shell (boot TWRP, or grant root)" >&2; exit 1; }

PHYS="boot init_boot vendor_boot dtbo vbmeta vbmeta_system md1img lk tee tzapp scp sspm mcupm spmfw gz dpm pi_img mcf_ota vcp connsys_bt connsys_gnss connsys_wifi logo"
VEND="vendor vendor_dlkm system_dlkm"
dump() {  # <partition> <device path>
  adb exec-out "$SU dd if=$2 bs=1048576 2>/dev/null" > "$OUT/${1}_a.img"
  local got want
  got=$(stat -c %s "$OUT/${1}_a.img")
  want=$(adb shell "$SU blockdev --getsize64 $2" | tr -d '\r')
  [ "$got" = "$want" ] && [ "$got" -gt 0 ] || { echo "ERROR: ${1}_a: got $got bytes, partition is $want" >&2; exit 1; }
  echo "${1}_a $got"
}
for p in $PHYS; do dump "$p" "/dev/block/by-name/${p}_a"; done
for p in $VEND; do
  if adb shell "$SU test -e /dev/block/mapper/${p}_a" 2>/dev/null; then dump "$p" "/dev/block/mapper/${p}_a"
  else dump "$p" "/dev/block/by-name/${p}_a"; fi
done
echo "Done: $OUT"