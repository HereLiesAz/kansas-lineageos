#!/system/bin/sh
# Runs inside TWRP (pushed and run by flash.sh / flash.bat). Prepares tzapp_a for the Trustonic TEE
# and clears FRP:
#  - TbStorage: the TEE secure store; without it the screen lock PIN is refused.
#  - links to the two large trustlets (Goodix fingerprint 05060000..., 04010000...3545) that live in
#    /vendor/app/mcRegistry. The daemon only looks in /mnt/vendor/tzapp, which is too small to hold them.
#  - zero frp (fastboot erase frp is denied on this phone).
T=/mnt/vendor/tzapp
mkdir -p $T
mount /dev/block/by-name/tzapp_a $T 2>/dev/null
mkdir -p $T/TbStorage && chown system:system $T/TbStorage && chmod 0770 $T/TbStorage \
  && chcon u:object_r:mobicore_data_file:s0 $T/TbStorage || { echo "TWRP-PHASE-FAIL TbStorage"; exit 1; }
for f in 05060000000000000000000000000000.tabin 04010000000000000000000000003545.tabin; do
  ln -sf /vendor/app/mcRegistry/$f $T/$f
  chown -h system:system $T/$f
  chcon -h u:object_r:mnt_vendor_trustlet_file:s0 $T/$f
  [ -L $T/$f ] || { echo "TWRP-PHASE-FAIL link $f"; exit 1; }
done
sync
umount $T
dd if=/dev/zero of=/dev/block/by-name/frp bs=1M count=1 2>/dev/null
echo "TWRP-PHASE-OK"