# kansas-lineageos

LineageOS 23.2 for the Moto G 2025 (`kansas`, MediaTek Dimensity 6300). Personal
device, personal build. NetHunter is out of scope.

## Status

| Stage | State |
|---|---|
| Device facts captured | Done: [docs/stock-layout.md](docs/stock-layout.md) |
| Recovery | Default: TWRP (XDA, RomLord14495), already in `vendor_boot_a`: see [docs/stock-layout.md](docs/stock-layout.md#recovery). Opt-in: Lineage Recovery, built into `vendor_boot.img` (likely fails to mount root as built: Blockers, item 3) |
| Partition backup script | Written, not yet confirmed run: [scripts/backup-partitions.sh](scripts/backup-partitions.sh) |
| Device tree | Builds system, system_ext and product images: [device/motorola/kansas](device/motorola/kansas). Not yet booted on hardware. |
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
4. Slot switch: an A/B install flips to the other slot. Slot `_b` is an older build
   (patch levels 2024-05-05 and 2025-08-01, rollback index 9 against 22) and its
   `md1img_b` and `init_boot_b` may not carry the owner's patches. See
   [docs/protected-partitions.md](docs/protected-partitions.md).

## Install model

Lineage's `system`, `system_ext` and `product` run on the stock vendor in slot `_a`.
Stock is already split this way: system, system_ext and product are the
`kansas_g_sys` build, everything else is `kansas_g_hal`
([docs/protected-partitions.md](docs/protected-partitions.md)). No Motorola blobs are
shipped or needed. `boot`, `init_boot` (Magisk), `dtbo`, `vendor`, `vendor_dlkm`,
`system_dlkm` and every vbmeta stay stock and are never written. `vendor_boot` keeps
TWRP by default; replacing it with Lineage Recovery is opt-in (see below).

## Install (UNTESTED draft)

Not run on hardware yet. Prerequisites: XT2513-1 on stock `W1VKS36H.9-12-12`, a
partition backup ([scripts/backup-partitions.sh](scripts/backup-partitions.sh)), the stock
firmware zip for rollback, current platform-tools.

~~~
adb reboot bootloader
fastboot reboot fastboot
fastboot snapshot-update cancel
fastboot flash system system.img
fastboot flash system_ext system_ext.img
fastboot flash product product.img
fastboot -w
fastboot reboot
~~~

- The images come from `out/target/product/kansas/`.
- `snapshot-update cancel` is only needed if a virtual A/B update is pending.
- `-w` wipes userdata. It is probably required across a different system build, not confirmed.
- `vendor_boot` is not flashed: TWRP stays in the current slot. Back up `vendor_boot_a`
  anyway ([scripts/backup-partitions.sh](scripts/backup-partitions.sh)). These steps write
  only system, system_ext and product.
- Opt in to Lineage Recovery: `fastboot flash vendor_boot vendor_boot.img`. Not advised
  yet: it likely fails to mount root (Blockers, item 3), and it never booted. Restore
  TWRP with `fastboot flash vendor_boot device/motorola/kansas/prebuilts/twrp_vendor_boot.img`
  (or your backup).
- These commands write the current slot. Do not flash any other partition.
- Rollback: extract the stock `system`, `system_ext` and `product` from the firmware's
  `super.img` (`lpunpack`) and flash them the same way.
- The `lineage_kansas-ota.zip` is not the install path. Its A/B payload targets the
  inactive slot, and slot `_b` has no vendor ([docs/stock-layout.md](docs/stock-layout.md)).

## Caveats

- Never booted. No hardware (Wi-Fi, modem, camera, audio, NFC, fingerprint) is verified.
- Verified boot is unresolved. The stock vbmeta chain describes the stock `system`;
  a new `system` only boots if the patched `lk` skips verification, which is an
  inference, not a test ([docs/protected-partitions.md](docs/protected-partitions.md)).
  The fallback, flashing vbmeta with verification disabled, writes a protected
  partition and is not part of this guide.
- Whether Lineage boots with the Magisk `init_boot` is untested.
- Whether stock vendor (Android 13 HAL build, VINTF target level 7) satisfies
  Lineage's framework compatibility matrix is untested ([docs/vintf.md](docs/vintf.md)).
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

Then `breakfast kansas` and `m otapackage`. The device tree carries a `recovery.fstab`
(needed for the OTA graph to exist), a VINTF manifest taken from the phone, and a
framework compatibility matrix for the stock vendor's HALs (`docs/vintf.md`). Build
state: the system, system_ext and product images build; the OTA package step is being
finished. Nothing has been booted.

## Layout

~~~
docs/stock-layout.md           device facts, each marked verified or TODO
docs/protected-partitions.md   partitions carrying owner patches; never flash list
scripts/backup-partitions.sh   Termux (root) backup of identity and boot partitions
scripts/extract-prebuilts.sh     regenerate kernel, dtb and dtbo from stock firmware
device/motorola/kansas/        Lineage device tree skeleton
kernel/                        stock-kernel reuse plan
~~~

Never commit partition dumps. `nvram`, `nvdata`, `nvcfg`, `persist`, `proinfo`
and `protect*` hold IMEI and calibration data.

## Repository automation

Automation comes from the central `HereLiesAz/workflows` catalog. See
`.github/workflow-request.yml` and `.github/WORKFLOW_POLICY.md`. Do not add
`.github/workflows` implementations here.

`version.properties` is the canonical project version state.
