#!/data/data/com.termux/files/usr/bin/bash
# Back up identity, calibration and boot partitions on a rooted kansas, from Termux.
# Output goes to $HOME/kansas-backup. NEVER commit the output: it contains IMEI
# and calibration data.
set -eu
out="$HOME/kansas-backup"
mkdir -p "$out"
for p in nvram nvdata nvcfg persist prodpersist proinfo protect1 protect2 sec1 seccfg utags hw cid \
         boot_a init_boot_a vendor_boot_a dtbo_a vbmeta_a vbmeta_system_a lk_a md1img_a; do
  su -c "dd if=/dev/block/by-name/$p bs=1M 2>/dev/null" > "$out/$p.img"
done
sha256sum "$out"/*.img > "$out/SHA256SUMS"
