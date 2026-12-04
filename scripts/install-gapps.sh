#!/system/bin/sh
# Install LiteGapps superlite into slot B. Runs ON THE PHONE, in TWRP (adb shell). GApps are
# not part of this ROM; this is for people who want them.
#
#   adb push scripts/install-gapps.sh /tmp/
#   adb push LiteGapps-superlite-arm64-16.0-YYYYMMDD-official.zip /tmp/
#   adb shell sh /tmp/install-gapps.sh /tmp/LiteGapps-superlite-arm64-16.0-YYYYMMDD-official.zip
#
# Use superlite only (https://litegapps.github.io). Other variants (user, pixel) and other
# packages (NikGapps core, MindTheGapps) need more room than slot B has; NikGapps core skipped
# GmsCore for lack of space and left a Play Store without Play services. /tmp is RAM and works
# when /sdcard is not decrypted.
# The script stops before changing anything unless /product has about 270 MB free
# (docs/install-slot-b.md, "GApps"). It writes only slot B.

# Payload of LiteGapps-superlite-arm64-16.0-20261204: product 271335068 B (GmsCore, Phonesky,
# two sync adapters) + system_ext ~1.1 MB. Limits are in KiB, with a little slack.
NEED_PRODUCT=270000
NEED_SYSTEM_EXT=2048

die() { echo "ERROR: $*" >&2; exit 1; }

ZIP="$1"
[ -n "$ZIP" ] || die "usage: sh install-gapps.sh /path/to/LiteGapps-superlite-arm64-16.0-YYYYMMDD-official.zip"
[ -f "$ZIP" ] || die "zip not found: $ZIP"
case "$(basename "$ZIP")" in
  LiteGapps-superlite-arm64-16.0-*-official.zip) ;;
  *) die "use LiteGapps superlite for arm64, Android 16.0 (LiteGapps-superlite-arm64-16.0-*-official.zip)" ;;
esac
SIZE=$(ls -l "$ZIP" | awk '{print $5}')
[ "$SIZE" -le 157286400 ] || die "that zip is too large for superlite ($SIZE bytes)"

[ "$(getprop ro.boot.slot_suffix)" = "_b" ] || die "slot suffix is not _b; this only writes slot B"
[ -e /dev/block/mapper/product_b ] || die "product_b not found (is this TWRP with the super partition mapped?)"

# Free KiB of a slot B partition, mounted read-only.
free_kib() {
  m="/mnt/gchk_$1"
  mkdir -p "$m"; umount "$m" 2>/dev/null
  mount -o ro "/dev/block/mapper/$1_b" "$m" 2>/dev/null || die "cannot mount $1_b (erofs is read-only; it must be ext4)"
  f=$(df -k "$m" | awk 'NR==2 {print $4}')
  umount "$m"
  case "$f" in ''|*[!0-9]*) die "could not read free space of $1_b" ;; esac
  echo "$f"
}
has() {
  m="/mnt/gchk_$1"
  mkdir -p "$m"; umount "$m" 2>/dev/null
  mount -o ro "/dev/block/mapper/$1_b" "$m" 2>/dev/null || return 1
  [ -e "$m/$2" ]; r=$?
  umount "$m"
  return $r
}

PROD=$(free_kib product) || exit 1
SEXT=$(free_kib system_ext) || exit 1
echo "Free: product $PROD KiB (need $NEED_PRODUCT), system_ext $SEXT KiB (need $NEED_SYSTEM_EXT)"
if [ "$PROD" -lt "$NEED_PRODUCT" ] || [ "$SEXT" -lt "$NEED_SYSTEM_EXT" ]; then
  die "not enough room in slot B for LiteGapps superlite. Nothing was changed. See docs/install-slot-b.md, 'GApps'."
fi

echo "Installing $ZIP ..."
twrp install "$ZIP"
echo "twrp install returned $?; checking the result."

OK=1
has product priv-app/GmsCore/GmsCore.apk || OK=0
has product priv-app/Phonesky/Phonesky.apk || OK=0
has system_ext priv-app/GoogleServicesFramework/GoogleServicesFramework.apk || OK=0
if [ "$OK" -ne 1 ]; then
  die "incomplete install. Do NOT boot: a Play Store without Play services may hang the boot. Re-flash the slot B system set (docs/install-slot-b.md) to clear it."
fi
echo "Installed: GmsCore, Phonesky and GoogleServicesFramework are present. Reboot to system."