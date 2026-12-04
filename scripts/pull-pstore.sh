#!/bin/bash
# Pull the previous boot's pstore (kernel console + logcat tail) from a phone in TWRP.
# The only evidence of a boot that never reached adb. Holds one boot: pull before booting again.
# Usage: scripts/pull-pstore.sh <out_dir>      (ADB=adb.exe to use the Windows adb)
set -euo pipefail
ADB=${ADB:-adb}; OUT=${1:?usage: pull-pstore.sh <out_dir>}
mkdir -p "$OUT"
$ADB shell 'ls -l /sys/fs/pstore'
$ADB pull /sys/fs/pstore/. "$OUT"
echo "console-ramoops-0 = kernel/init log; pmsg-ramoops-0 = logcat tail (use: strings -n 6)"