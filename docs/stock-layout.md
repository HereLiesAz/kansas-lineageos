# Stock layout: Moto G 2025 (`kansas`)

Source of every "verified" row: output the device owner pasted on 11/27/2026
(`getprop` subset, `uname -a`, `su -c ls -l /dev/block/by-name`). Rows marked
inferred or TODO are not verified.

## Verified

| Item | Value |
|---|---|
| `ro.product.vendor.device` | `kansas` |
| Build number (user-reported) | `W1VK36H.9-12-12-2` |
| `ro.build.version.sdk` / `sdk_full` | `36` / `36.0` |
| `ro.product.cpu.abilist` | `arm64-v8a` (32-bit lists empty: 64-bit only) |
| `ro.treble.enabled` | `true` |
| `ro.vndk.version` | `33` (vendor is Android 13) |
| `ro.boot.dynamic_partitions` | `true` |
| `ro.boot.slot_suffix` | `_a` (A/B) |
| Kernel | `5.15.189-android13-8-00018-g9c82b71884fd-ab14885418`, built Fri Feb 13 15:46:08 UTC 2026 |
| Marketing name (Geekbench listing) | `motorola moto g - 2025` |

## Inferred (confirm)

- GKI kernel: the `android13-5.15` suffix follows Google's GKI naming.
- Boot header v4: `init_boot` and `vendor_boot` exist. Confirm with `unpack_bootimg`.
- SoC is Dimensity 6300 (MT6835): taken from public spec listings, not from the device.

## Physical partitions (from `/dev/block/by-name`)

- A/B pairs: `boot`, `init_boot`, `vendor_boot`, `dtbo`, `vbmeta`, `vbmeta_system`,
  `lk`, `logo`, `tee`, `tzapp`, `gz`, `scp`, `sspm`, `mcupm`, `dpm`, `vcp`, `spmfw`,
  `pi_img`, `mcf_ota`, `md1img`, `connsys_bt`, `connsys_gnss`, `connsys_wifi`,
  `preloader`.
- Unslotted: `super`, `userdata`, `metadata`, `misc`, `para`, `boot_para`,
  `persist`, `prodpersist`, `proinfo`, `protect1`, `protect2`, `nvram`, `nvdata`,
  `nvcfg`, `sec1`, `seccfg`, `efuse`, `efuseBackup`, `utags`, `utagsBackup`,
  `cid`, `hw`, `carrier`, `frp`, `expdb`, `flashinfo`, `kpan`, `logs`, `logks`,
  `otp`, `pstore`, `sp`, `dram_para`, `pad0` to `pad5`.
- Logical partitions live inside `super`. Their names and sizes are not yet known.

Do not touch the MediaTek firmware partitions (`lk`, `preloader`, `tee`, `gz`,
`scp`, `sspm`, `mcupm`, `dpm`, `vcp`, `spmfw`, `md1img`, `connsys_*`).

## TODO: collect from the device

~~~
adb shell getprop ro.board.platform
adb shell getprop ro.product.board
adb shell getprop ro.product.first_api_level
adb shell getprop ro.build.fingerprint
adb shell getprop ro.build.version.security_patch
adb shell su -c 'cat /proc/cmdline'
adb shell su -c 'cat /vendor/etc/fstab.*'
adb shell su -c 'lptools dump || true'
~~~

Also needed: `boot_a`, `init_boot_a`, `vendor_boot_a` images, to read the boot
header version and the kernel cmdline.
