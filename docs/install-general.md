# Install (full firmware, both slots)

Status: `scripts/release/flash.bat` (Windows, with WSL for the `super` build) was run end to end on one
phone on 12/06/2026 with the official `W1VKS36H.9-12-12` firmware: it flashed both slots, ran the TWRP
step and ended in TWRP; slot A then booted to Lineage, through the setup wizard.
Slot B was flashed but never booted. `flash.sh` (Linux/WSL) is the same flow and has not been run on a
phone. Nothing has been tried on another unit.

One `super` is built for both slots, from the firmware's own `vendor`, `vendor_dlkm` and
`system_dlkm` plus this release's `system`, `system_ext` and `product`. Everything is
written from the bootloader and fastbootd is not used for the flash, so no stock `product`
can crowd out the new layout. No Google apps are included.

## What this does not cover

- **Unlocking.** The bootloader must accept the images. This repository ships no `lk` and
  explains no unlock. The script never writes `lk`; the one on the phone stays.
- **Other units.** XT2513-1, MT6835. Use the firmware zip for your own SKU and carrier
  (Motorola's `flashfile.xml` names the model; the script checks for `kansas`).

## Warnings

- **Erases** `userdata`, `metadata`, `frp` and `debug_token`: all data and the Google
  account lock. The script asks y/n once.
- **Overwrites** both slots' firmware set, `boot`, `vendor_boot` (TWRP), `init_boot`
  (Lineage's), `vbmeta` (stock, verity and verification disabled) and `super`.
- **Never writes** `lk`, `md1img` (modem), `preloader`, `efuse`, `gpt`, `seccfg`,
  `nvdata`, `nvcfg`, `nvram`, `protect1`, `protect2`, `persist`, `proinfo`, `prodpersist`,
  `expdb`, `tzapp_b` (the bootloader denies it). IMEI, radio calibration, SIM-unlock state
  and bootloader-unlock state stay. Motorola's own flash list erases `nvdata`; this one does not.
- **Anti-rollback.** Use a firmware zip whose patch level is not older than the phone's.
  An older one may be rejected, or may brick. Check the phone's level first.
- Images are signed with the AOSP test keys.
- **Boot slot A.** Unlock patches (s0meguy1's `lk`, Articfox291's modem patch) live on slot A.
  Rollback to A at any time: `fastboot --set-active=a`.

## Steps

1. **Back up.** `scripts/backup-partitions.sh` (Termux, root).
2. **Get the files**: the release zip (images, `SHA256SUMS.txt`, scripts, `twrp_vendor_boot.img`),
   unzipped, and the official Motorola firmware zip for your phone.
3. **Tools.** `adb` and `fastboot` (current platform-tools). To build `super.img` the script
   needs `unzip`, `sha256sum`, `simg2img`, `img2simg`, `lpunpack` and `lpmake` on Linux or in WSL
   (from a LineageOS host build, `out/host/linux-x86/bin`; pass that folder as `--tools`).
4. **Flash.** Run from the unzipped release folder, phone on with USB debugging or in the bootloader.
   Windows:
   ~~~
   flash.bat --firmware <firmware.zip or folder> --tools <WSL path to host bin> [--work <dir>]
   ~~~
   Linux / WSL:
   ~~~
   ./flash.sh --firmware <firmware.zip or folder> [--tools <host bin dir>] [--work <dir>]
   ~~~
   It checks the image hashes, unpacks the firmware, builds `super.img` (about 4.8 GB sparse, in
   the work folder; slow on a Windows drive), then asks `Continue? (y/n)`. On `y` it flashes both
   slots' firmware, `vendor_boot` (TWRP), `init_boot` and `vbmeta`, flashes `super`, erases the partitions
   above, sets slot A active and reboots to TWRP.
5. **TWRP, automatic.** In TWRP the script creates `TbStorage` on `tzapp_a` (needed for a screen lock;
   the PIN is refused without it), links the two large trustlets from `/vendor/app/mcRegistry`
   into `tzapp_a` (needed for the fingerprint), zeroes `frp`, and reboots to TWRP again. It prints
   `TWRP-PHASE-OK`. By hand:
   ~~~
   adb shell mount /dev/block/by-name/tzapp_a /mnt/vendor/tzapp
   adb shell "mkdir -p /mnt/vendor/tzapp/TbStorage && chown system:system /mnt/vendor/tzapp/TbStorage && chmod 0770 /mnt/vendor/tzapp/TbStorage && chcon u:object_r:mobicore_data_file:s0 /mnt/vendor/tzapp/TbStorage"
   adb shell "for f in 05060000000000000000000000000000.tabin 04010000000000000000000000003545.tabin; do ln -sf /vendor/app/mcRegistry/\$f /mnt/vendor/tzapp/\$f; chown -h system:system /mnt/vendor/tzapp/\$f; chcon -h u:object_r:mnt_vendor_trustlet_file:s0 /mnt/vendor/tzapp/\$f; done"
   adb shell sync
   adb shell umount /mnt/vendor/tzapp
   adb shell dd if=/dev/zero of=/dev/block/by-name/frp bs=1M count=1
   ~~~
6. **GApps (optional, yours to supply).** The phone is left in TWRP so you can flash a Google apps
   zip. None is included or linked. See Space below, then reboot to system. First boot takes 3 to 5 minutes.

## Space

`super` is 8,355,053,568 bytes, group maximum 8,352,956,416. Per slot, raw (`simg2img` of the release images):

| Image | Bytes | Free after flash |
|---|---|---|
| system | 1,429,237,760 | 512 MiB |
| system_ext | 618,516,480 | 128 MiB |
| product | 1,041,047,552 | 512 MiB |

Three images 3,088,801,792 per slot, two slots 6,177,603,584, plus two firmware vendor sets of
567,750,656 (vendor 553,607,168, vendor_dlkm 13,795,328, system_dlkm 348,160) = 7,313,104,896.
Spare 1,039,851,520 against the group maximum.

The images are ext4 so zips can be flashed from recovery (erofs is read-only whatever its size).
They carry fixed inode counts (system 16,384, system_ext 8,192, product 8,192; `build-images.sh`).
With the default the tables were sized to the files present (product: 640 inodes, all used) and a
GApps zip failed with "No space left on device" while 233 MB were free. `scripts/release/verify-images.sh`
checks the counts.

## GApps notes (12/06/2026, one test, not a recommendation)

Space is the limit: all three partitions together have about 1.1 GB free, `/product` and `/system`
512 MiB each, `/system_ext` 128 MiB. NikGapps "omni" (arm64, Android 16, 20260222) wants 1.25 GB and does not
fit whole. With `/sdcard/NikGapps/nikgapps.config` setting these to `0` it installed and booted:
DigitalWellbeing, GoogleClock, GoogleCalculator, Drive, GoogleMaps, DeviceHealthServices,
GoogleCalendar, GoogleKeep (Play Store gets them later). `/product` was then 96% full.
A GApps zip that wants a Pixel launcher or other Pixel packages needs a bigger variant than the
layout holds. `scripts/install-gapps.sh` is written for LiteGapps superlite only.

## If it does not boot

Boot TWRP, then `scripts/pull-pstore.sh <dir>`. Read `console-ramoops-0` for init and
kernel lines and `pmsg-ramoops-0` (`strings -n 6`) for the logcat tail. pstore holds only
the last boot. Back to stock: flash the firmware zip with Motorola's own tool.