# prebuilts

Extracted from stock firmware XT2513-1 KANSAS BOOST `W1VKS36H.9-12-12` by
`scripts/extract-prebuilts.sh` (unpack_bootimg.py), unmodified.

| File | Source | SHA-256 |
|---|---|---|
| `Image.gz` | `boot.img` kernel | `257343ffc5596ea853c809c7c62b0cbb0a23cac3987b9281ad27c067acff8012` |
| `kansas.dtb` | `vendor_boot.img` dtb | `38692d745df0331434780944de62f1b4e5c5b1a0f72ece8a773efa673aad5a08` |
| `dtbo.img` | `dtbo.img` | `80c8ba7a90cef0c94ede33e49f11a93b5691cac603acca7cbdf896832117ad05` |

Not from stock firmware:

| File | Source | SHA-256 |
|---|---|---|
| `twrp_vendor_boot.img` | TWRP 3.7.1-12-0 for Android 16, XDA, RomLord14495; the default recovery. 64 MiB, header v4. Byte-identical to the image flashed in `vendor_boot_a` and `vendor_boot_b` | `10fbe44a410c7f073c69f4520350619eeeebd3af57fde2f2c07bdf2877e6a9d8` |

The TWRP image is a third-party binary and not a build output. Its recovery ramdisk may
contain Motorola files; the redistribution terms are unverified. It fails AVB verification
against the stock `vbmeta` (see `docs/protected-partitions.md`).

The kernel is Linux 5.15.189 (GPL-2.0). Motorola has not published the source for this exact
build ([kernel/README.md](../../../../kernel/README.md)). `../vendor_ramdisk_modules/` was built against it.
