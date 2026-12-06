#!/usr/bin/env bash
# Frees space in tzapp so fingerprints can be enrolled (all 5, not just one). Run on the booted
# phone, USB debugging on, after the first boot. Needs adb root (userdebug build).
#
# Why: tzapp is a 10 MB partition. Moto's trustlet-backup step copies /vendor/app/mcRegistry
# into it once, which leaves ~0.5 MB for the TEE secure store. Enrolment's last step writes
# the template there and fails ("No space left", GF_ERROR_WRITE_SECURE_OBJECT_FAILED).
# The 6 MB 05060000000000000000000000000000.tabin on tzapp is a copy of the live vendor file;
# fix-tzapp.device.sh deletes it ONLY if its SHA-256 equals the vendor copy, and keeps a backup
# in /data/local/tmp/tzbak. It touches nothing else; no partition is written offline.
#
#   ./fix-fingerprint.sh
set -euo pipefail
cd "$(dirname "$0")"
adb root >/dev/null; sleep 3
adb push fix-tzapp.device.sh /data/local/tmp/ >/dev/null
adb shell sh /data/local/tmp/fix-tzapp.device.sh
echo "Now delete failed fingerprints in Settings and enrol again."