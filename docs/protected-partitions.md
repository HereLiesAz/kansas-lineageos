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
| `init_boot_a`, `init_boot_b` | Rooted | Root walkthrough section 5 | `init_boot_a` dump: the decompressed ramdisk contains `overlay.d/sbin/magisk.xz` and `.backup/.magisk`, so it is Magisk-patched (verified). `init_boot_b` unverified. |

## Never flash from this repository

`lk`, `preloader`, `tee`, `gz`, `scp`, `sspm`, `mcupm`, `dpm`, `vcp`, `spmfw`,
`md1img`, `md1dsp`, `md1arm7`, `md3img`, `connsys_*`, `nvram`, `nvdata`, `nvcfg`,
`persist`, `prodpersist`, `proinfo`, `protect1`, `protect2`, `seccfg`, `sec1`,
`efuse`, `otp`.

## What actually limits the Lineage package

- `AB_OTA_PARTITIONS` in `device/motorola/kansas/BoardConfig.mk` is the only list in
  this repository that decides what an OTA flashes. It excludes everything above.
  It does not stop a person flashing by hand with `fastboot` or `dd`.
- `init_boot` is still in that list. A Lineage OTA replaces the rooted image, so root
  is lost and has to be re-patched after each flash.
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
