#!/bin/bash
# Pull the stock HIDL service manager pieces from YOUR phone's slot A (read-only).
# Why: with PRODUCT_SHIPPING_API_LEVEL 35 the Lineage build installs no hwservicemanager,
# and the stock Android 13 vendor needs it (docs/bringup-log.md, finding 3). The binaries
# are Motorola/Google stock files: they are pulled from your own device and never committed.
#
# Needs: phone in TWRP (adb in `recovery`), slot A's system_ext readable.
# Usage: scripts/pull-stock-hidl.sh <out_dir>      (ADB=adb.exe to use the Windows adb)
set -euo pipefail
ADB=${ADB:-adb}
OUT=${1:?usage: pull-stock-hidl.sh <out_dir>}
mkdir -p "$OUT"
$ADB shell 'mkdir -p /tmp/sea; mount | grep -q " /tmp/sea " || mount -t erofs -o ro /dev/block/mapper/system_ext_a /tmp/sea'
pull() { $ADB pull "/tmp/sea/$1" "$OUT/$2" >/dev/null && echo "pulled $2"; }
pull bin/hwservicemanager                                   hwservicemanager
pull etc/init/hwservicemanager.rc                           hwservicemanager.rc
pull bin/hw/android.hidl.allocator@1.0-service              android.hidl.allocator@1.0-service
pull etc/init/android.hidl.allocator@1.0-service.rc         android.hidl.allocator@1.0-service.rc
pull etc/vintf/manifest/android.hidl.allocator@1.0-service.xml android.hidl.allocator@1.0-service.xml
$ADB shell 'umount /tmp/sea' || true