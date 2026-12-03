# kansas-lineageos

LineageOS 23.2 for the Moto G 2025 (`kansas`, MediaTek Dimensity 6300). Personal
device, personal build. NetHunter is out of scope.

## Status

| Stage | State |
|---|---|
| Device facts captured | Done: [docs/stock-layout.md](docs/stock-layout.md) |
| Recovery | TWRP (XDA, RomLord14495) installed in `vendor_boot`: see [docs/stock-layout.md](docs/stock-layout.md#recovery) |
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
3. A Lineage-built `vendor_boot` would overwrite TWRP. Do not flash it.
4. Slot switch: an A/B install flips to the other slot. Slot `_b` is an older build
   (patch levels 2024-05-05 and 2025-08-01, rollback index 9 against 22) and its
   `md1img_b` and `init_boot_b` may not carry the owner's patches. See
   [docs/protected-partitions.md](docs/protected-partitions.md).

## Install model

Lineage's `system`, `system_ext` and `product` run on the stock vendor in slot `_a`.
Stock is already split this way: system, system_ext and product are the
`kansas_g_sys` build, everything else is `kansas_g_hal`
([docs/protected-partitions.md](docs/protected-partitions.md)). No Motorola blobs are
shipped or needed. `boot`, `vendor_boot` (TWRP), `init_boot` (Magisk), `dtbo`,
`vendor`, `vendor_dlkm`, `system_dlkm` and every vbmeta stay stock and are never
written.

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

Prerequisites: a Lineage 23.2 tree, this repository's `device/motorola/kansas/` in it,
and `device/motorola/kansas/prebuilts/` with `Image.gz`, `kansas.dtb` and `dtbo.img`
from your own stock firmware. Prebuilts are firmware, so they are not committed
(`.gitignore:13-14`). Extract them:

~~~
scripts/extract-prebuilts.sh <firmware.zip> device/motorola/kansas/prebuilts
~~~

The script needs `unpack_bootimg.py` (`ANDROID_BUILD_TOP` or `UNPACK_BOOTIMG`) and prints
whether the result matches the firmware it was verified against (W1VKS36H.9-12-12).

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
scripts/extract-prebuilts.sh     kernel, dtb and dtbo from your own stock firmware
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
