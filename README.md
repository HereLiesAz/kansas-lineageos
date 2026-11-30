# motog-kansas-nethunter

LineageOS 23.2 with full Kali NetHunter (custom kernel) for the Moto G 2025
(`kansas`, MediaTek Dimensity 6300). Personal device, personal build.

## Status

| Stage | State |
|---|---|
| Device facts captured | Done: [docs/stock-layout.md](docs/stock-layout.md) |
| Recovery | TWRP (XDA, RomLord14495) installed in `vendor_boot`: see [docs/stock-layout.md](docs/stock-layout.md#recovery) |
| Partition backup script | Written, not yet confirmed run: [scripts/backup-partitions.sh](scripts/backup-partitions.sh) |
| Device tree | Skeleton only: [device/motorola/kansas](device/motorola/kansas) |
| Kernel | Not started: [kernel/README.md](kernel/README.md) |

## Blockers

1. Motorola kernel and vendor-module source for build `W1VK36H.9-12-12-2`: not confirmed published.
2. A clean stock `vendor_boot` for `W1VK36H.9-12-12-2`. The dumped `vendor_boot_a` is TWRP.
   `boot_a` and `init_boot_a` are not verified stock either (the device is rooted).
3. Kernel source found: `MotorolaMobilityLLC/kernel-mtk`, branch
   `android-16-release-w1vks36h.9-12-9-8-5` (5.15.189). Not the same build as
   `W1VK36H.9-12-12-2`; closeness is unverified. `cfg80211` and `mac80211` are
   loaded vendor modules on the device (verified).
4. A Lineage-built `vendor_boot` would overwrite TWRP. Do not flash it.
5. Slot switch: an A/B install flips to the other slot, whose `md1img_b`, `vbmeta_b`
   and `init_boot_b` may not carry the owner's patches. See
   [docs/protected-partitions.md](docs/protected-partitions.md).

## Layout

~~~
docs/stock-layout.md           device facts, each marked verified or TODO
docs/protected-partitions.md   partitions carrying owner patches; never flash list
scripts/backup-partitions.sh   Termux (root) backup of identity and boot partitions
device/motorola/kansas/        Lineage device tree skeleton
kernel/                        NetHunter-on-GKI notes
~~~

Never commit partition dumps. `nvram`, `nvdata`, `nvcfg`, `persist`, `proinfo`
and `protect*` hold IMEI and calibration data.

## Repository automation

Automation comes from the central `HereLiesAz/workflows` catalog. See
`.github/workflow-request.yml` and `.github/WORKFLOW_POLICY.md`. Do not add
`.github/workflows` implementations here.

`version.properties` is the canonical project version state.
