# Install (full firmware, both slots)

Status: **not yet run on a phone.** `scripts/flash-firmware.sh` was dry-run on 12/04/2026
against the official `W1VKS36H.9-12-12` firmware zip with a stand-in `fastboot`: it built
the `super` and issued the calls below in order. Nothing was flashed and the result has
not been booted. Nothing has been tried on another unit.

One `super` is built for both slots, from the firmware's own `vendor`, `vendor_dlkm` and
`system_dlkm` plus this repository's `system`, `system_ext` and `product`. Everything is
written from the bootloader. Fastbootd is not used, so no stock `product` can crowd out
the new layout.

## What this does not cover

- **Unlocking.** The bootloader must accept the images. This repository ships no `lk` and
  explains no unlock. The script never writes `lk`; the one on the phone stays.
- **Other units.** XT2513-1, MT6835. Use the firmware zip for your own SKU and carrier
  (Motorola's `flashfile.xml` names the model; the script checks for `kansas`).

## Warnings

- **Erases** `userdata`, `metadata`, `frp` and `debug_token`: all data and the Google
  account lock. The script asks you to type YES.
- **Overwrites** both slots' firmware set, `boot`, `vendor_boot` (TWRP), `init_boot`
  (Lineage's), `vbmeta` (stock, verity and verification disabled) and `super`.
- **Never writes** `lk`, `md1img` (modem), `preloader`, `efuse`, `gpt`, `seccfg`,
  `nvdata`, `nvcfg`, `nvram`, `protect1`, `protect2`, `persist`, `proinfo`, `prodpersist`,
  `expdb`. IMEI, radio calibration, SIM-unlock state and bootloader-unlock state stay.
  Motorola's own flash list erases `nvdata`; this script does not.
- **Anti-rollback.** Use a firmware zip whose patch level is not older than the phone's.
  An older one may be rejected, or may brick. Check the phone's level first.
- Images are signed with the AOSP test keys.

## Steps

1. **Back up.** `scripts/backup-partitions.sh` (Termux, root).
2. **Get the files**: the release images and `SHA256SUMS.txt` (or build, `README.md`,
   Building), and the official firmware zip for your phone.
3. **Tools.** `fastboot`, `unzip`, `lpmake`, `lpunpack`, `simg2img`, `img2simg` on PATH
   (from a LineageOS host build, `out/host/linux-x86/bin`).
4. **Flash**, phone in the bootloader:
   ~~~
   scripts/flash-firmware.sh --firmware <firmware.zip> --release <release folder>
   ~~~
   It checks hashes, unpacks the firmware, builds `super.img` (about 4.8 GB sparse, in
   `./fw-work`), asks for YES, writes both slots' firmware, `vendor_boot`, `init_boot` and
   `vbmeta`, flashes `super`, erases the partitions above, sets slot A active and reboots to TWRP.
5. **TWRP, automatic.** After the reboot to TWRP the script creates `TbStorage` on `tzapp_a`
   (needed for a screen lock; the PIN is refused without it), zeroes `frp`, and reboots to TWRP
   again. Needs adb. By hand:
   ~~~
   adb shell mount /dev/block/by-name/tzapp_a /mnt/vendor/tzapp
   adb shell "mkdir -p /mnt/vendor/tzapp/TbStorage && chown system:system /mnt/vendor/tzapp/TbStorage && chmod 0770 /mnt/vendor/tzapp/TbStorage && chcon u:object_r:mobicore_data_file:s0 /mnt/vendor/tzapp/TbStorage"
   adb shell sync
   adb shell umount /mnt/vendor/tzapp
   adb shell dd if=/dev/zero of=/dev/block/by-name/frp bs=1M count=1
   ~~~
   Install GApps (below) now if you want them, then reboot to system.
   First boot takes 3 to 5 minutes.

## Space

`super` is 8,355,053,568 bytes, group maximum 8,352,956,416. Per slot, raw:

| Image | Bytes | Free after flash |
|---|---|---|
| system | 1,423,441,920 | 512 MiB |
| system_ext | 589,967,360 | 128 MiB |
| product | 1,039,069,184 | 512 MiB |

Three images 3,052,478,464 per slot, two slots 6,104,956,928, plus two vendor sets of
567,750,656 = 7,240,458,240. Spare 1,112,498,176. The images are ext4 so zips flashed
from recovery can write to them (erofs is read-only whatever its size).

## GApps (optional, not part of the build)

The ROM ships no Google apps. Use **LiteGapps superlite** (arm64, 16.0) with
`scripts/install-gapps.sh`, which runs on the phone in TWRP and writes only the active slot.
Install again if you switch slots. `/tmp` is RAM and works when `/sdcard` is not decrypted.

~~~
adb push scripts/install-gapps.sh /tmp/
adb push LiteGapps-superlite-arm64-16.0-YYYYMMDD-official.zip /tmp/
adb shell sh /tmp/install-gapps.sh /tmp/LiteGapps-superlite-arm64-16.0-YYYYMMDD-official.zip
~~~

Its payload is about 271 MB into `/product` (GmsCore 176.6 MB, Phonesky 88.9 MB, two sync
adapters) plus about 1 MB into `/system_ext`; `/product` has 512 MiB free. Superlite only:
NikGapps core skipped GmsCore for lack of space on the old layout and left a Play Store
without Play services. The script stops before changing anything if space is short, and
checks afterwards that GmsCore, Phonesky and GoogleServicesFramework are all present.

## If it does not boot

Boot TWRP, then `scripts/pull-pstore.sh <dir>`. Read `console-ramoops-0` for init and
kernel lines and `pmsg-ramoops-0` (`strings -n 6`) for the logcat tail. pstore holds only
the last boot. Back to stock: flash the firmware zip with Motorola's own tool.