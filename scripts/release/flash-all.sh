#!/usr/bin/env bash
# One command: dump your slot A, free the fingerprint store, flash both slots, set slot A
# active, reboot. Runs dump-slot-a.sh and flash-general.sh; keep them and fix-tzapp.device.sh in
# this folder.
#
# Start with the phone booted into TWRP (must already be installed) or Android with root. USB connected.
# ERASES userdata and slot A's stock system, system_ext and product. Back up first.
#
#   ./flash-all.sh [--dump <folder>] [--yes]
#
#   --dump  where your slot A dump goes (default ./slot-a-dump). Reused if already complete.
#   --yes   skip the confirmation prompt.
set -euo pipefail
cd "$(dirname "$0")"

DUMP="slot-a-dump"; YES=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dump) DUMP="${2:-}"; shift 2 ;;
    --yes) YES="--yes"; shift ;;
    *) echo "usage: $0 [--dump <folder>] [--yes]" >&2; exit 2 ;;
  esac
done
for t in adb fastboot; do command -v "$t" >/dev/null || { echo "ERROR: $t not on PATH" >&2; exit 2; }; done

echo "== 1/4 Checking the phone"
state=$(adb get-state 2>/dev/null || true)
if [ "$state" != "device" ] && [ "$state" != "recovery" ]; then
  echo "ERROR: no adb device. Boot TWRP first (it must already be installed) and connect USB." >&2; exit 1
fi
dev=$(adb shell getprop ro.product.device | tr -d '\r')
[ "$dev" = "kansas" ] || { echo "ERROR: this phone is '$dev', not kansas (Moto G 2025). Stopping." >&2; exit 1; }

echo "== 2/4 Dumping slot A to $DUMP"
if [ -f "$DUMP/system_dlkm_a.img" ]; then
  echo "Dump already complete, reusing it."
else
  ./dump-slot-a.sh "$DUMP"
fi

echo "== 3/4 Fingerprint fix (frees space on tzapp so all fingerprints enrol)"
adb push fix-tzapp.device.sh /tmp/fix-tzapp.device.sh >/dev/null
adb shell sh /tmp/fix-tzapp.device.sh | tr -d '\r' | tee /tmp/flash-all-fixtz.$$ || true
grep -q '^FIXTZ:\(DONE\|ALREADY\)' /tmp/flash-all-fixtz.$$ || echo "WARNING: fingerprint fix not applied (see above). Flashing continues; enrolment may fail at the last scan."
rm -f /tmp/flash-all-fixtz.$$

echo "== 4/4 Flashing both slots"
adb reboot bootloader
for _ in $(seq 1 30); do fastboot getvar product >/dev/null 2>&1 && break; sleep 2; done
fastboot getvar product >/dev/null 2>&1 || { echo "ERROR: phone did not reach the bootloader" >&2; exit 1; }
./flash-general.sh --dump "$DUMP" --wipe $YES
fastboot set_active a
fastboot reboot
echo "Done. First boot takes 3 to 5 minutes. Then enrol your fingerprints."
echo "Keep $DUMP: it is your slot A firmware backup."