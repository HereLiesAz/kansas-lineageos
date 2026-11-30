# Protected partitions: Moto G 2025 (`kansas`)

Partitions that carry the owner's patches, or that must never be written by anything
in this repository. Sources: `unlock_xt2513.sh` and the root-image walkthrough the
owner uploaded (neither is stored here), and the dumps analysed in this repository.

## Patched by the owner

| Partition | Change | Source | State |
|---|---|---|---|
| `md1img_a` | Modem image patched and re-signed (CERT2) | `unlock_xt2513.sh:100`; the script only touches slot `_a` (lines 15-19, 34, 100) | Stated by owner. Stock backup lives at `/sdcard/modem_work/backup/md1img_a_STOCK.img` on the phone, not in this repository. |
| `lk` | Patched bootloader used to unlock | Owner's statement | Patch source not seen. Unverified. |
| `vbmeta`, `vbmeta_system` | Verification disabled, both slots | Root walkthrough section 0 and 5 | Stated by owner. Not read from the device. |
| `init_boot_a`, `init_boot_b` | Rooted; custom charger autoboot | Dump analysed 11/29/2026 | `init_boot_a` dump (11/27): Magisk 31.1 (version string read from `overlay.d/sbin/magisk.xz`), `KEEPVERITY=true`, `KEEPFORCEENCRYPT=true`, `PREINITDEVICE=sdc18`. Also `overlay.d/init.autoboot.rc` and `sbin/autoboot.sh`: on charger boot, above 5% battery it sets `ro.bootmode=normal` and reboots, else polls every 60 s. Not part of Magisk. `init_boot_b` unverified. The root walkthrough says Magisk v27 and v30.7 bootloop its reference unit and names KernelSU Next; it never tried 31.1. Whether the flashed image is still this one is unverified. |

### Stock `init_boot` handles

Use these to verify a clean image from firmware before trusting it. Parsed from the
dump's AVB footer, which is stale stock metadata.

- Magisk's recorded SHA-1 of the stock file it patched: `be81e8c3c048e961bd39b64fc8061e88fad63627`.
- Descriptor `image_size` 3289088, salt `03eb26fe…`, digest
  `11d3ddc09e1c2ccf571890d364744bf63651341f2e4c72b45ed263f398d9d09b`. Expected check:
  `sha256(salt ‖ first 3289088 bytes) == digest`. Not yet run on a real stock image.
- Footer fingerprint `motorola/kansas_g_hal/kansas:13/W1VK36H.9-12-12-2/9e129`, patch 2026-09-01.
- Ramdisk `build.prop` says `kansas_g_sys:16/W1VK36M.9-12-12-2/4c9769`. The `M` versus
  `H` difference is unexplained.

## Never flash from this repository

`lk`, `preloader`, `tee`, `gz`, `scp`, `sspm`, `mcupm`, `dpm`, `vcp`, `spmfw`,
`md1img`, `md1dsp`, `md1arm7`, `md3img`, `connsys_*`, `nvram`, `nvdata`, `nvcfg`,
`persist`, `prodpersist`, `proinfo`, `protect1`, `protect2`, `seccfg`, `sec1`,
`efuse`, `otp`.

## What actually limits the Lineage package

- `AB_OTA_PARTITIONS` in `device/motorola/kansas/BoardConfig.mk` is the only list in
  this repository that decides what an OTA flashes. It excludes everything above.
  It does not stop a person flashing by hand with `fastboot` or `dd`.
- `init_boot` is not in that list, so an OTA keeps Magisk and the autoboot script.
  Whether Lineage boots on the stock `init_boot` ramdisk is untested.
- `vendor_boot` holds TWRP. Do not flash a Lineage-built `vendor_boot.img`.

## Slot switch

An A/B or virtual A/B install writes the inactive slot and boots it. That slot's
`md1img_b`, `vbmeta_b` and `init_boot_b` may not carry the patches above. Whether
this happens on the owner's TWRP and Lineage install path is unverified.
Before installing, check these on both slots, and keep the stock `md1img_a`
backup and the patched `patched.padded.img` off the repository. `*.img` is ignored by
`.gitignore:13`.

## Blobs

Extract proprietary blobs from the live phone, not from factory firmware. A patched
`vendor` or `vendor_dlkm` would otherwise be replaced by an unpatched one.
