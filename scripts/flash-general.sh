#!/usr/bin/env bash
# General install, BOTH slots. Lineage goes into slot A and slot B, so the phone boots it
# whichever slot is active. Slot A keeps your own vendor, vendor_dlkm, system_dlkm, kernel and
# firmware untouched; slot B gets a copy of them from your dump of slot A (stock slot B
# firmware is a mismatched set and will not boot). Slot A's stock system, system_ext and
# product are ERASED (they must go: stock product alone fills 3.8 GB of super).
#
# Run from the folder holding SHA256SUMS.txt, system.img, system_ext.img, product.img,
# init_boot.img. Needs YOUR OWN dump of slot A (the *_a.img files: boot, init_boot,
# vendor_boot, dtbo, vbmeta, vbmeta_system, md1img, lk, tee, tzapp, scp, sspm, mcupm, spmfw,
# gz, dpm, pi_img, mcf_ota, vcp, connsys_bt, connsys_gnss, connsys_wifi, logo, vendor,
# vendor_dlkm, system_dlkm). Never use a dump from another phone.
#
#   ./flash-general.sh --dump <dump folder> [--wipe] [--yes]
#
#   --wipe  fastboot -w. ERASES userdata (shared by both slots). Needed on first install.
#   --yes   skip the confirmation prompt.
#
# Writes only: system, system_ext, product, init_boot, vbmeta (both slots) and, on slot B
# only, vendor, vendor_dlkm, system_dlkm and the firmware set copied from your dump. Every
# other partition, and every protected partition of slot A, is refused.
set -euo pipefail
cd "$(dirname "$0")"

DUMP=""; WIPE=0; YES=0
while [ $# -gt 0 ]; do
  case "$1" in
    --dump) DUMP="${2:-}"; shift 2 ;;
    --wipe) WIPE=1; shift ;;
    --yes) YES=1; shift ;;
    *) echo "usage: $0 --dump <dump folder> [--wipe] [--yes]" >&2; exit 2 ;;
  esac
done
[ -d "$DUMP" ] || { echo "ERROR: --dump <folder> required" >&2; exit 2; }

PHYS="boot vendor_boot dtbo vbmeta_system md1img lk tee tzapp scp sspm mcupm spmfw gz dpm pi_img mcf_ota vcp connsys_bt connsys_gnss connsys_wifi logo"
VEND="vendor vendor_dlkm system_dlkm"
for n in $PHYS $VEND vbmeta; do
  [ -f "$DUMP/${n}_a.img" ] || { echo "ERROR: missing $DUMP/${n}_a.img" >&2; exit 2; }
done
sha256sum -c SHA256SUMS.txt

ALLOW='^((system|system_ext|product|init_boot|vbmeta)_[ab]|(vendor|vendor_dlkm|system_dlkm|boot|vendor_boot|dtbo|vbmeta_system|md1img|lk|tee|tzapp|scp|sspm|mcupm|spmfw|gz|dpm|pi_img|mcf_ota|vcp|connsys_bt|connsys_gnss|connsys_wifi|logo)_b)$'
fb() {
  local i n=$#; local -a a=("$@")
  for ((i = 0; i < n - 1; i++)); do
    case "${a[i]}" in
      flash|delete-logical-partition|create-logical-partition|resize-logical-partition|erase)
        [[ "${a[i+1]}" =~ $ALLOW ]] || { echo "ERROR: refusing: fastboot $*" >&2; exit 1; } ;;
    esac
  done
  echo "fastboot $*"
  fastboot "$@"
}

raw_size() {   # Android sparse header: block size at byte 12, block count at 16
  if [ "$(od -An -t x4 -N4 "$1" | tr -d ' ')" = "ed26ff3a" ]; then
    set -- "$1" $(od -An -t u4 -j12 -N8 "$1"); echo $(( $2 * $3 ))
  else stat -c %s "$1"; fi
}
wait_fb() { for _ in $(seq 1 30); do fastboot getvar product >/dev/null 2>&1 && return 0; sleep 2; done; echo "ERROR: phone not found" >&2; exit 1; }
userspace() { fastboot getvar is-userspace 2>&1 | grep -q 'is-userspace: *yes'; }

if [ "$YES" != 1 ]; then
  echo "This ERASES slot A's stock Android (system, system_ext, product) and overwrites slot B."
  read -r -p "Type YES to continue: " ans; [ "$ans" = YES ] || exit 1
fi

# Phase 1, bootloader: slot B firmware copy, init_boot and vbmeta for both slots.
if userspace; then fb reboot bootloader; sleep 8; fi
wait_fb
for p in $PHYS; do fb flash "${p}_b" "$DUMP/${p}_a.img"; done
for s in a b; do
  fb flash "init_boot_$s" init_boot.img
  fb --disable-verity flash "vbmeta_$s" "$DUMP/vbmeta_a.img"
done

# Phase 2, fastbootd: logical partitions.
fb reboot fastboot; sleep 8; wait_fb
fb snapshot-update cancel || echo "snapshot-update cancel: nothing pending"
for s in a b; do for p in system system_ext product; do fb delete-logical-partition "${p}_$s" || echo "${p}_$s absent"; done; done
for p in $VEND; do fb delete-logical-partition "${p}_b" || echo "${p}_b absent"; done
for s in a b; do
  for p in system system_ext product; do
    fb create-logical-partition "${p}_$s" "$(raw_size $p.img)"
    fb flash "${p}_$s" "$p.img"
  done
done
for p in $VEND; do
  fb create-logical-partition "${p}_b" "$(raw_size "$DUMP/${p}_a.img")"
  fb flash "${p}_b" "$DUMP/${p}_a.img"
done

[ "$WIPE" = 1 ] && fb -w
echo "Read the vbmeta flags back before booting: they must be non-zero."
echo "Done. fastboot reboot"