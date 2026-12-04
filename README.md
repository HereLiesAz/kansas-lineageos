# kansas-lineageos

LineageOS 23.2 for the Moto G 2025 (`kansas`, MediaTek Dimensity 6300). Personal
device, personal build. NetHunter is out of scope.

## Status

| Stage | State |
|---|---|
| Device facts captured | Done: [docs/stock-layout.md](docs/stock-layout.md) |
| Recovery | Default: TWRP (XDA, RomLord14495), in `vendor_boot`: see [docs/stock-layout.md](docs/stock-layout.md#recovery). Opt-in: Lineage Recovery, built into `vendor_boot.img` (likely fails to mount root as built: Blockers, item 3) |
| Partition backup script | Written, not yet confirmed run: [scripts/backup-partitions.sh](scripts/backup-partitions.sh) |
| Device tree | Builds ext4 system, system_ext and product images (erofs vendor set): [device/motorola/kansas](device/motorola/kansas). **Boots on slot B** (12/04/2026): [docs/install-slot-b.md](docs/install-slot-b.md), [docs/bringup-log.md](docs/bringup-log.md) |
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
   (patch levels 2024-05-05 and 2025-08-01, rollback index 9 against 22). The slot-B
   install replaces its firmware set with copies of slot `_a`'s (so `md1img_b` is a copy
   of the patched `md1img_a`) and flashes the Lineage `init_boot` to `init_boot_b`
   ([docs/install-slot-b.md](docs/install-slot-b.md)). See
   [docs/protected-partitions.md](docs/protected-partitions.md).

## Install model

Lineage's `system`, `system_ext` and `product` run on the stock vendor in slot `_a`.
Stock is already split this way: system, system_ext and product are the
`kansas_g_sys` build, everything else is `kansas_g_hal`
([docs/protected-partitions.md](docs/protected-partitions.md)). No Motorola blobs are
shipped or needed. `boot`, `init_boot` (Magisk), `dtbo`, `vendor`, `vendor_dlkm`,
`system_dlkm` and every vbmeta stay stock and are never written. `vendor_boot` keeps
TWRP by default; replacing it with Lineage Recovery is opt-in (see below).

## Install

Verified on one unit (12/04/2026): [docs/install-slot-b.md](docs/install-slot-b.md). It
installs into slot `_b`, leaves slot `_a` stock, and needs `fastboot -w`, which erases
`userdata` for both slots. One step copies protected partitions from your own slot A into
`_b`; read the warnings there before running anything. Prerequisites: XT2513-1 on stock
`W1VKS36H.9-12-12`, a partition backup
([scripts/backup-partitions.sh](scripts/backup-partitions.sh)), the stock firmware zip
for rollback, current platform-tools.

- Rollback to slot A at any time: `fastboot --set-active=a`.
- The `lineage_kansas-ota.zip` is not the install path. Its A/B payload targets the
  inactive slot, and slot `_b` has no vendor ([docs/stock-layout.md](docs/stock-layout.md)).
- The earlier single-slot draft (flash `system`, `system_ext`, `product` into the current
  slot) was never run and is removed.

## Caveats

- Verified on hardware: boot to the setup wizard, Wi-Fi, Bluetooth. Modem and eSIM,
  camera, audio, NFC, fingerprint and sensors are unverified; a new PIN does not save
  ([docs/known-issues.md](docs/known-issues.md)).
- Verified boot is off for slot B. The stock vbmeta chain describes the stock `system`
  and `product`; with flags 0 init fails dm-verity on Lineage's images. The install flashes
  stock `vbmeta_a` into `vbmeta_b` with verity disabled (flags 1). That writes a vbmeta
  partition of the `_b` slot; slot A's vbmeta is untouched
  ([docs/bringup-log.md](docs/bringup-log.md), Ruled out).
- The Lineage `init_boot` is on slot B. Lineage on the Magisk `init_boot` is untested.
- Stock vendor (Android 13 HAL build, VINTF target level 7) boots under Lineage's
  framework with the HIDL service manager present; the VINTF fit is otherwise untested
  ([docs/vintf.md](docs/vintf.md)).
- Images are signed with the AOSP test keys.
- Expect SELinux denials: there is no device sepolicy.
- No Google apps ship in the build, and none are planned. Optional, user-run: LiteGapps
  superlite via `scripts/install-gapps.sh` on the phone in TWRP. Space-limited; read
  "GApps" in [docs/install-slot-b.md](docs/install-slot-b.md) first.

## Building

Prerequisites: a Lineage 23.2 tree and this repository's `device/motorola/kansas/` in it.
The stock kernel (`Image.gz`), dtb and dtbo are committed in
`device/motorola/kansas/prebuilts/` (GPL, from `W1VKS36H.9-12-12`; see the README there),
next to `vendor_ramdisk_modules/`. Nothing needs extracting. To regenerate them from other
firmware: `scripts/extract-prebuilts.sh <firmware.zip> device/motorola/kansas/prebuilts`
(needs `unpack_bootimg.py` via `ANDROID_BUILD_TOP` or `UNPACK_BOOTIMG`; it reports whether
the result matches the verified firmware). The early modules must match the kernel.

Before building, run `scripts/apply-patches.sh <tree>` (an edit to the shared Lineage
sepolicy repository, lost by `repo sync`). Then `breakfast kansas` and `m otapackage`. The device tree carries a `recovery.fstab`
(needed for the OTA graph to exist), a VINTF manifest taken from the phone, and a
framework compatibility matrix for the stock vendor's HALs (`docs/vintf.md`). Build
state: the system, system_ext and product images build and boot (slot B); the OTA package
step is being finished.

## Layout

~~~
docs/stock-layout.md           device facts, each marked verified or TODO
docs/protected-partitions.md   partitions carrying owner patches; never flash list
docs/install-general.md        general install on the active slot (not yet run end to end)
docs/install-slot-b.md         legacy dual-boot install that booted, with warnings
docs/bringup-log.md            why it looped and what fixed each stage
docs/known-issues.md           what works, what fails, what is unverified
scripts/backup-partitions.sh   Termux (root) backup of identity and boot partitions
scripts/extract-prebuilts.sh     regenerate kernel, dtb and dtbo from stock firmware
scripts/dump-slot-a.ps1        dump slot A over adb with root (install step 2)
scripts/flash-slot-b.ps1       legacy: flash slot B only, from the dump and the build
scripts/flash-general.ps1      flash the active slot (system, system_ext, product, init_boot, vbmeta)
scripts/apply-patches.sh       apply patches/ to the shared Lineage tree
scripts/pull-stock-hidl.sh     pull hwservicemanager pieces from your slot A (TWRP)
scripts/patch-system-ext-hidl.sh  add them to the built system_ext
scripts/pull-pstore.sh         read the last boot's log from TWRP
scripts/install-gapps.sh       optional, runs on the phone in TWRP: LiteGapps superlite with space checks
patches/                       edits to repositories outside this one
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
