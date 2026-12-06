#!/system/bin/sh
# Frees space in tzapp so fingerprints can be enrolled. Works in TWRP or in booted Android (root),
# on any firmware. tzapp holds backup copies of the vendor trustlets (Moto's backup step copies
# /vendor/app/mcRegistry into it); they leave too little room for the TEE secure store.
# This deletes backup files from tzapp, largest first, ONLY when a file is byte-identical to the
# same-named file in YOUR vendor_a, and stops as soon as MINFREE KB are free. Nothing else.
# Vendor comes from /vendor when Android is up, else vendor_a mounted read-only here.
# Env: MINFREE=<KB> (default 4096), DRY=1 (list, delete nothing).
# Prints FIXTZ:DONE, FIXTZ:ALREADY, FIXTZ:SKIP <why> or FIXTZ:ERROR <why>.
MINFREE=${MINFREE:-4096}; DRY=${DRY:-0}
MNT=/mnt/vendor/tzapp; VM=/tmp/fixtz_vendor; HERE=0; VHERE=0
cleanup() { sync; [ "$HERE" = 1 ] && umount $MNT; [ "$VHERE" = 1 ] && umount $VM; }
if ! grep -q " $MNT " /proc/mounts; then
  mkdir -p $MNT
  mount -t ext4 /dev/block/by-name/tzapp_a $MNT || { echo "FIXTZ:ERROR cannot mount tzapp_a"; exit 1; }
  HERE=1
fi
if [ -d /vendor/app/mcRegistry ]; then V=/vendor/app/mcRegistry
else
  mkdir -p $VM
  for dev in /dev/block/mapper/vendor_a /dev/block/by-name/vendor_a; do
    [ -e $dev ] && { mount -o ro $dev $VM 2>/dev/null || mount -t erofs -o ro $dev $VM 2>/dev/null || mount -t ext4 -o ro $dev $VM 2>/dev/null; } && { VHERE=1; break; }
  done
  V=$VM/app/mcRegistry
fi
[ -d "$V" ] || { cleanup; echo "FIXTZ:SKIP vendor_a not readable, nothing deleted"; exit 0; }
free() { set -- $(df -k $MNT | tail -1); echo $4; }
[ "$(free)" -ge "$MINFREE" ] && { cleanup; echo "FIXTZ:ALREADY $(free) KB free"; exit 0; }
n=0
for f in $(ls -S $MNT); do
  [ "$(free)" -ge "$MINFREE" ] && break
  [ -f "$MNT/$f" ] && [ -f "$V/$f" ] || continue
  [ "$(sha256sum "$MNT/$f" | cut -c1-64)" = "$(sha256sum "$V/$f" | cut -c1-64)" ] || continue
  if [ "$DRY" = 1 ]; then echo "would delete $f"; n=$((n+1)); continue; fi
  mkdir -p /data/local/tmp/tzbak 2>/dev/null && cp "$MNT/$f" /data/local/tmp/tzbak/ 2>/dev/null
  rm "$MNT/$f" && sync && n=$((n+1)) && echo "deleted $f"
done
[ "$DRY" = 1 ] && { cleanup; echo "FIXTZ:SKIP dry run, $n would be deleted"; exit 0; }
setprop persist.vendor.tl.already_backup true 2>/dev/null
now=$(free); cleanup
if [ "$now" -ge "$MINFREE" ]; then echo "FIXTZ:DONE $now KB free"; else echo "FIXTZ:SKIP only $now KB free after deleting $n identical files"; fi