#!/usr/bin/env bash
# Extract the three prebuilts the build needs from YOUR OWN stock firmware.
# They are never committed (.gitignore: *.img, *.bin; prebuilts/ is Motorola's).
#
#   scripts/extract-prebuilts.sh <firmware.zip | dir containing the .img files> [out-dir]
#
# Produces, in out-dir (default device/motorola/kansas/prebuilts):
#   Image.gz     kernel, from boot.img        (boot header v4: kernel only)
#   kansas.dtb   device tree, from vendor_boot.img
#   dtbo.img     copied from dtbo.img
#
# Needs: python3, unzip (for a zip), unpack_bootimg.py (AOSP system/tools/mkbootimg;
# found via $UNPACK_BOOTIMG or $ANDROID_BUILD_TOP).
#
# Verified 12/03/2026 against XT2513-1 KANSAS BOOST W1VKS36H.9-12-12; expected sha256:
#   Image.gz   257343ffc5596ea853c809c7c62b0cbb0a23cac3987b9281ad27c067acff8012
#   kansas.dtb 38692d745df0331434780944de62f1b4e5c5b1a0f72ece8a773efa673aad5a08
#   dtbo.img   80c8ba7a90cef0c94ede33e49f11a93b5691cac603acca7cbdf896832117ad05
# Other firmware gives other hashes; the script reports a mismatch and does not fail.
set -euo pipefail

src=${1:?usage: $0 <firmware.zip|dir> [out-dir]}
repo=$(cd "$(dirname "$0")/.." && pwd)
out=${2:-$repo/device/motorola/kansas/prebuilts}
unpack=${UNPACK_BOOTIMG:-${ANDROID_BUILD_TOP:+$ANDROID_BUILD_TOP/system/tools/mkbootimg/unpack_bootimg.py}}
[ -n "${unpack:-}" ] && [ -f "$unpack" ] || { echo "set UNPACK_BOOTIMG or ANDROID_BUILD_TOP (unpack_bootimg.py not found)" >&2; exit 1; }

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [ -d "$src" ]; then
  for f in boot.img vendor_boot.img dtbo.img; do cp "$src/$f" "$work/$f"; done
else
  unzip -o -q "$src" boot.img vendor_boot.img dtbo.img -d "$work"
fi

python3 "$unpack" --boot_img "$work/boot.img" --out "$work/boot_out" >/dev/null
python3 "$unpack" --boot_img "$work/vendor_boot.img" --out "$work/vb_out" >/dev/null

mkdir -p "$out"
cp "$work/boot_out/kernel" "$out/Image.gz"
cp "$work/vb_out/dtb" "$out/kansas.dtb"
cp "$work/dtbo.img" "$out/dtbo.img"

expected="257343ffc5596ea853c809c7c62b0cbb0a23cac3987b9281ad27c067acff8012  Image.gz
38692d745df0331434780944de62f1b4e5c5b1a0f72ece8a773efa673aad5a08  kansas.dtb
80c8ba7a90cef0c94ede33e49f11a93b5691cac603acca7cbdf896832117ad05  dtbo.img"
actual=$(cd "$out" && sha256sum Image.gz kansas.dtb dtbo.img)
if [ "$actual" = "$expected" ]; then
  echo "prebuilts match the verified firmware (W1VKS36H.9-12-12)"
else
  echo "prebuilts extracted, hashes differ from the verified firmware:" >&2
  echo "$actual" >&2
fi
