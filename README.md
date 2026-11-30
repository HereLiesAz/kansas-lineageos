# kansas-lineageos

LineageOS 23.2 for the Moto G 2025 (`kansas`, MediaTek Dimensity 6300). Personal
device, personal build. NetHunter is out of scope.

## Status

| Stage | State |
|---|---|
| Device facts captured | Done: [docs/stock-layout.md](docs/stock-layout.md) |
| Recovery | TWRP (XDA, RomLord14495) installed in `vendor_boot`: see [docs/stock-layout.md](docs/stock-layout.md#recovery) |
| Partition backup script | Written, not yet confirmed run: [scripts/backup-partitions.sh](scripts/backup-partitions.sh) |
| Device tree | Skeleton only: [device/motorola/kansas](device/motorola/kansas) |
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

## Layout

~~~
docs/stock-layout.md           device facts, each marked verified or TODO
docs/protected-partitions.md   partitions carrying owner patches; never flash list
scripts/backup-partitions.sh   Termux (root) backup of identity and boot partitions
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
