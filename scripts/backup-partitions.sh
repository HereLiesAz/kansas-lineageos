#!/data/data/com.termux/files/usr/bin/bash
# Back up identity, calibration and boot partitions on a rooted kansas, from Termux.
# Output goes to $OUT, default /mnt/media_rw/7AC9-AE61/kansas/backup (the owner's
# external exFAT card, 11/30/2026; root can write there, Termux's own shell cannot).
# Override with: OUT=/some/dir bash scripts/backup-partitions.sh
# NEVER commit the output: it contains IMEI and calibration data.
set -eu
out="${OUT:-/mnt/media_rw/7AC9-AE61/kansas/backup}"
su -c "mkdir -p '$out'"
for p in nvram nvdata nvcfg persist prodpersist proinfo protect1 protect2 sec1 seccfg utags hw cid \
         boot_a init_boot_a vendor_boot_a dtbo_a vbmeta_a vbmeta_system_a lk_a md1img_a; do
  su -c "dd if=/dev/block/by-name/$p of='$out/$p.img' bs=1M 2>/dev/null"
done
su -c "cd '$out' && sha256sum *.img > SHA256SUMS"
