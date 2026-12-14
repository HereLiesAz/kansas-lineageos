# kansas-lineageos

LineageOS 23.2 for the Moto G 2025 (`kansas`, MediaTek Dimensity 6300). Personal
device, personal build. NetHunter is out of scope.

## Status

| Stage | State |
|---|---|
| Device facts captured | Done: [docs/stock-layout.md](docs/stock-layout.md) |
| Recovery | Default: TWRP (XDA, RomLord14495), in `vendor_boot`: see [docs/stock-layout.md](docs/stock-layout.md#recovery). Opt-in: Lineage Recovery, built into `vendor_boot.img` (likely fails to mount root as built: Blockers, item 3) |
| Partition backup script | Written, not yet confirmed run: [scripts/backup-partitions.sh](scripts/backup-partitions.sh) |
| Device tree | Builds ext4 system, system_ext and product images (erofs vendor set): [device/motorola/kansas](device/motorola/kansas). Booted on slot B (12/04/2026, earlier layout). The full-firmware install is written, not yet run on a phone: [docs/install-general.md](docs/install-general.md), [docs/bringup-log.md](docs/bringup-log.md) |
| Hardware | Wi-Fi and Bluetooth verified. Everything else unverified; PIN save and eSIM fail: [docs/known-issues.md](docs/known-issues.md) |
| Kernel | Reuse the stock kernel from `boot_a` (verified): [kernel/README.md](kernel/README.md) |

## Blockers

1. No published kernel source for build `W1VK36H.9-12-12-2`. The newest kansas tag in
   `MotorolaMobilityLLC/kernel-mtk` is `MMI-W1VKS36H.9-12-9-8-5`. Not needed while the
   stock kernel is reused.
2. Clean stock `vendor_boot` and `init_boot`. `boot_a` is verified self-consistent and
   unpatched ([kernel/README.md](kernel/README.md)). `vendor_boot_a` is TWRP.
   `init_boot_a` is Magisk 31.1 plus a custom charger-autoboot script
   ([docs/protected-partitions.md](docs/protected-partitions.md)).
3. The Lineage `vendor_boot.img` is opt-in, not flashed by default. As built, its platform
   ramdisk (9.3 MB) holds the 195 stock early-boot `.ko` (GPL, committed in
   `device/motorola/kansas/vendor_ramdisk_modules`) and `first_stage_ramdisk`, but no
   `init`, `sepolicy` or `prop.default`. The stock one is a 27.6 MB root filesystem. It
   likely fails to mount root. Not booted. A fix needs the stock platform ramdisk.
4. Slot switch: an A/B install flips to the other slot. Slot `_b` was an older build
   (patch levels 2024-05-05 and 2025-08-01, rollback index 9 against 22). The install
   flashes the stock firmware set to both slots, builds one `super` for both, and flashes
   the Lineage `init_boot` to both ([docs/install-general.md](docs/install-general.md)). See
   [docs/protected-partitions.md](docs/protected-partitions.md).

## Install model

Lineage's `system`, `system_ext` and `product` go into both slots, on the stock vendor
from slot A (copied to slot B). Stock is already split this way: system, system_ext and
product are the `kansas_g_sys` build, everything else is `kansas_g_hal`
([docs/protected-partitions.md](docs/protected-partitions.md)). No Motorola blobs are
shipped or needed. `vendor`, `vendor_dlkm`, `system_dlkm`, `boot`, `dtbo` and the
firmware set stay your own. `init_boot` becomes Lineage's and `vbmeta` becomes a
verity-disabled copy of your own stock one, on both slots. `vendor_boot` keeps TWRP by
default; replacing it with Lineage Recovery is opt-in (see below).

## Install

[docs/install-general.md](docs/install-general.md): `scripts/release/flash.bat` (Windows, WSL builds `super`) or `flash.sh` takes the
official Motorola firmware zip for your XT2513 and the release images, builds a `super`
for both slots, asks y/n once, flashes everything from the bootloader and leaves the phone in TWRP.
Run end to end once on one phone (12/06/2026, Windows). It erases `userdata`, `metadata` and `frp`, and leaves `lk`, the modem and all identity and
calibration partitions alone. Needs an unlocked XT2513-1, a partition backup
([scripts/backup-partitions.sh](scripts/backup-partitions.sh)), current platform-tools,
`lpmake`, `lpunpack`, `simg2img` and `img2simg`.

- Rollback to slot A at any time: `fastboot --set-active=a`.
- The `lineage_kansas-ota.zip` is not the install path. Its A/B payload targets the
  inactive slot, and slot `_b` has no vendor ([docs/stock-layout.md](docs/stock-layout.md)).
- The earlier single-slot draft (flash `system`, `system_ext`, `product` into the current
  slot) was never run and is removed.

## Caveats

- Verified on hardware: boot to the setup wizard, Wi-Fi, Bluetooth. Modem and eSIM,
  camera, audio, NFC, fingerprint and sensors are unverified; a new PIN does not save
  ([docs/known-issues.md](docs/known-issues.md)).
- Verified boot is off. The stock vbmeta chain describes the stock `system`
  and `product`; with flags 0 init fails dm-verity on Lineage's images. The install flashes
  your own stock `vbmeta_a` into both `vbmeta_a` and `vbmeta_b` with verity disabled
  (flags 1)
  ([docs/bringup-log.md](docs/bringup-log.md), Ruled out).
- The Lineage `init_boot` is on both slots. Lineage on the Magisk `init_boot` is untested.
- Stock vendor (Android 13 HAL build, VINTF target level 7) boots under Lineage's
  framework with the HIDL service manager present; the VINTF fit is otherwise untested
  ([docs/vintf.md](docs/vintf.md)).
- Images are signed with the AOSP test keys.
- Expect SELinux denials: there is no device sepolicy.

## Building

Prerequisites: a Lineage 23.2 tree and this repository's `device/motorola/kansas/` in it.
The stock kernel (`Image.gz`), dtb and dtbo are committed in
`device/motorola/kansas/prebuilts/` (GPL, from `W1VKS36H.9-12-12`; see the README there),
next to `vendor_ramdisk_modules/`. Nothing needs extracting. To regenerate them from other
firmware: `scripts/extract-prebuilts.sh <firmware.zip> device/motorola/kansas/prebuilts`
(needs `unpack_bootimg.py` via `ANDROID_BUILD_TOP` or `UNPACK_BOOTIMG`; it reports whether
the result matches the verified firmware). The early modules must match the kernel.

Get the tree (LineageOS 23.2):

    repo init -u https://github.com/LineageOS/android.git -b lineage-23.2
    repo sync

Copy `device/motorola/kansas/` into it, then pull the IMS blobs. They are
Motorola/MediaTek property and are **not** in this repository, and the build needs
them. With the phone booted on **stock** firmware and reachable over adb, run from
this repository (under WSL prefix with `ADB=adb.exe`):

    scripts/extract-ims.sh
    cp -r device/motorola/kansas/ims/blobs <tree>/device/motorola/kansas/ims/

Before building, run `scripts/apply-patches.sh <tree>` (edits to shared repositories,
lost by `repo sync`). Then `breakfast kansas` and `m otapackage`. The device tree carries a `recovery.fstab`
(needed for the OTA graph to exist), a VINTF manifest taken from the phone, and a
framework compatibility matrix for the stock vendor's HALs (`docs/vintf.md`). Build
state: the system, system_ext and product images build and booted on slot B with the earlier layout; the OTA package
step is being finished.

For Evolution X see [evox/README.md](evox/README.md). Bluetooth audio needs the
separate Magisk module in [bluetooth-audio/](bluetooth-audio/README.md). Neither
build has been tried from a fresh clone.

## Layout

~~~
docs/stock-layout.md           device facts, each marked verified or TODO
docs/protected-partitions.md   partitions carrying owner patches; never flash list
docs/install-general.md        full firmware + Lineage install (run once on one phone)
docs/bringup-log.md            why it looped and what fixed each stage
docs/known-issues.md           what works, what fails, what is unverified
scripts/backup-partitions.sh   Termux (root) backup of identity and boot partitions
scripts/extract-prebuilts.sh     regenerate kernel, dtb and dtbo from stock firmware
scripts/release/flash.sh|.bat  stock firmware + Lineage into both slots, ends in TWRP (build-super.sh, twrp-phase.device.sh)
scripts/release/build-images.sh   system, system_ext, product with fixed inode counts; verify-images.sh checks them
scripts/apply-patches.sh       edits to shared Android repositories
scripts/pull-pstore.sh         read the last boot's log from TWRP
device/motorola/kansas/        Lineage device tree skeleton
kernel/                        stock-kernel reuse plan
~~~

Never commit partition dumps. `nvram`, `nvdata`, `nvcfg`, `persist`, `proinfo`
and `protect*` hold IMEI and calibration data.

## Credits

- TWRP for kansas: RomLord14495 (XDA).
- SIM-lock modem patch: [Articfox291/kansas-modem-unlock](https://github.com/Articfox291/kansas-modem-unlock) (MIT). This project never writes `md1img`.
- Bootloader unlocking (patched lk): [s0meguy1/kansas-unlock](https://github.com/s0meguy1/kansas-unlock) (MIT). This project never writes lk.
- LineageOS.

## Repository automation

Automation comes from the central `HereLiesAz/workflows` catalog. See
`.github/workflow-request.yml` and `.github/WORKFLOW_POLICY.md`. Do not add
`.github/workflows` implementations here.

`version.properties` is the canonical project version state.
