# Device layout: Moto G 2025 (`kansas`)

Source of every "verified" row: output the device owner pasted or attached on
11/27/2026 and 11/29/2026 (`getprop` subset, `uname -a`, `su -c ls -l
/dev/block/by-name`, `/vendor/etc/fstab.*`, `/proc/config.gz`, `blockdev`,
`lsmod`) and image dumps the owner uploaded. Rows marked inferred or TODO are
not verified.

## Verified

| Item | Value |
|---|---|
| `ro.product.vendor.device` / `ro.product.board` | `kansas` |
| `ro.board.platform` | `mt6835` |
| `ro.product.model` | `moto g - 2025` |
| `ro.boot.hardware.sku` | `XT2513-1` |
| `ro.build.fingerprint` | `motorola/kansas_g_sys/kansas:16/W1VK36H.9-12-12-2/9e129-4c9769:user/release-keys` |
| `ro.build.version.security_patch` | `2026-09-01` |
| `ro.product.first_api_level` | `35` |
| `ro.build.version.sdk` / `sdk_full` | `36` / `36.0` |
| `ro.product.cpu.abilist` | `arm64-v8a` (32-bit lists empty: 64-bit only) |
| `ro.treble.enabled` | `true` |
| `ro.vndk.version` | `33` (vendor is Android 13) |
| `ro.boot.dynamic_partitions` | `true` |
| `ro.boot.slot_suffix` | `_a` (A/B) |
| Kernel | `5.15.189-android13-8-00018-g9c82b71884fd-ab14885418`, built Fri Feb 13 15:46:08 UTC 2026 |
| `super` size | `8355053568` bytes (`blockdev --getsize64 /dev/block/by-name/super`) |
| `vendor_dlkm` modules in `modules.load` | 157 |
| Onboard Wi-Fi driver (loaded) | `wlan_drv_gen4m_6835` (MediaTek vendor module) |

## Filesystems (from `/vendor/etc/fstab.mt6835`)

- Logical partitions `system` (mounted at `/`), `system_ext`, `vendor`, `product`,
  `vendor_dlkm`, `system_dlkm`: fstab lists both `erofs` and `ext4`; `mount`
  (11/30/2026) shows all six as `erofs`, read-only, on `dm-7` to `dm-12`.
- `userdata`: `f2fs`, `fileencryption=aes-256-xts:aes-256-cts:v2+inlinecrypt_optimized+wrappedkey_v0`,
  `metadata_encryption=aes-256-xts:wrappedkey_v0`.
- `metadata`: `f2fs`.
- `ext4`: `protect1`, `protect2`, `nvdata`, `nvcfg`, `persist`, `prodpersist`, `logks`, `tzapp_a`.

## Kernel config (from `/proc/config.gz`)

- Built in: `USB_F_HID`, `USB_CONFIGFS_F_HID`, `USB_CONFIGFS`, ACM, ECM, NCM, EEM,
  mass storage, `HID`, `USB_HID`, `UHID`.
- Not set: `USB_CONFIGFS_RNDIS`. The RNDIS gadget function ships as the vendor
  module `mtk_usb_f_rndis.ko` (also `moto_f_usbnet.ko`) in `vendor_dlkm`.
- USB host Ethernet built in: `RTL8152`, `RTL8150`, `AX88179`, `AQC111`, CDC ECM/EEM/NCM.
  Not set: `USB_SERIAL`, `USB_NET_RNDIS_HOST`.
- `BPF_SYSCALL=y`, `KPROBES=y`, `SECURITY_SELINUX=y`.
- `MODULES=y`, `MODVERSIONS=y`, `TRIM_UNUSED_KSYMS=y`, `MODULE_SIG=y`,
  `MODULE_SIG_PROTECT=y`, `MODULE_SIG_FORCE` not set.
- `# CONFIG_CFG80211 is not set` in `/proc/config.gz`, which describes the GKI core
  image only. `lsmod` (11/29/2026) shows `cfg80211` (1462272 bytes, used by
  `wlan_drv_gen4m_6835` and `mac80211`) and `mac80211` (1376256 bytes) loaded as
  vendor modules. Motorola's `mgk_64_k515_defconfig:507,509` sets both to `=m`
  (kernel-mtk branch `android-16-release-w1vks36h.9-12-9-8-5`).

## Dynamic partitions (`lpdump`, 11/29/2026)

- Virtual A/B (`virtual_ab_device`), metadata version 10.2, slot count 3.
- `super` 8355053568 bytes. Groups `main_a` and `main_b`, each max 8352956416
  (2 MiB under `super`).
- Partitions: `product`, `system`, `system_dlkm`, `system_ext`, `vendor`,
  `vendor_dlkm`. No `odm`. `_b` copies other than `system_b` have no extents.

## Runtime kernel cmdline (`/proc/cmdline`, 11/29/2026)

Includes `kvm-arm.mode=protected`, `bootconfig`, `root=/dev/ram`, `loop.max_part=7`,
`firmware_class.path=/vendor/firmware`, and `bootopt=64S3,32N2,64N2`. The
`vendor_boot` header carries only `bootopt`; the bootloader adds the rest.

## Boot images

Parsed from the uploaded dumps. `vendor_boot_a_1.img` is TWRP (see Recovery), not
stock. The header and dtb are unchanged by TWRP; the ramdisks are not.

| Item | Value |
|---|---|
| `vendor_boot` header version | `4` |
| `vendor_boot` cmdline | `bootopt=64S3,32N2,64N2` |
| `kernel_addr` / `ramdisk_addr` / `tags_addr` = `dtb_addr` | `0x40000000` / `0x66f00000` / `0x47c80000` |
| `vendor_boot` `dtb_size` | `183159` |
| `vendor_boot` ramdisk table | entry 0 type 1 (platform) 2689074 bytes; entry 1 type 2 `recovery` 53813675 bytes |
| Dump sizes | `boot_a` 64 MiB, `vendor_boot_a` 64 MiB, `init_boot_a` 8 MiB |
| `boot_a`, `init_boot_a` | header v4 (parsed 11/27). Not verified stock: the device is rooted and they may be patched. |

## Recovery

TWRP 3.7.1-12-0 for Android 16, XDA thread "[RECOVERY] Moto G 5G 2025 (Kansas) TWRP"
by RomLord14495. It is installed in `vendor_boot_a`: recovery lives in the
`recovery` vendor ramdisk (type 2) of the header v4 `vendor_boot` image. The
dumped `vendor_boot_a_1.img` contains TWRP strings in that ramdisk.

- Dump SHA-256: `10fbe44a410c7f073c69f4520350619eeeebd3af57fde2f2c07bdf2877e6a9d8`.
- Default recovery is TWRP, already in `vendor_boot_a` (a prebuilt flash, not a build
  output). Lineage's own, built into `vendor_boot.img`, is the opt-in. Flashing it
  replaces this dump.
- No clean stock `vendor_boot` exists in this repo's inputs. Extract one from
  factory firmware for `W1VK36H.9-12-12-2`.

## Inferred (confirm)

- GKI kernel: the `android13-5.15` suffix follows Google's GKI naming.
- SoC is Dimensity 6300 (MT6835): public spec listings plus `ro.board.platform`.
- The `evoxdl/android_device_motorola_kansas` reference tree targets
  `W1VKS36M.9-12-9-8-3` with a 2026-03-05 patch level, a different build from this device.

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
- Logical partitions live inside `super`. Their sizes and group layout are not yet known.

Do not touch the MediaTek firmware partitions (`lk`, `preloader`, `tee`, `gz`,
`scp`, `sspm`, `mcupm`, `dpm`, `vcp`, `spmfw`, `md1img`, `connsys_*`).

## Collected 11/30/2026 (Termux, root)

- `ro.build.description`: `kansas_g_sys-user 16 W1VK36H.9-12-12-2 9e129-4c9769 release-keys MW-209`
- `ro.vendor.build.security_patch`: `2026-09-01`
- `ro.sf.lcd_density`: `280`
- `/proc/cpuinfo`: 8 cores, implementer `0x41`; 6 with part `0xd05` (A55), 2 with `0xd0b` (A76)
- `/dev/wmtWifi` exists (`crw-rw---- wifi wifi 470,0`)
- `/vendor_dlkm/lib/modules`: 198 entries (not split into `.ko` and other files)
- `/vendor/odm`: a directory containing `etc`

## TODO

- A clean stock `vendor_boot` (the dump is TWRP, and its platform ramdisk entry
  holds no `.ko` files) and a clean stock `init_boot` (the dump is Magisk 31.1) for
  `W1VK36H.9-12-12-2`. `boot_a` is verified self-consistent stock
  ([kernel/README.md](../kernel/README.md)).
- Cross-check `kansas-info3.txt`: it holds only the two `lsmod` rows and an unlabelled
  `353`. The `Features:` line from `/proc/cpuinfo` is still missing.

## vbmeta (dumped and parsed 11/30/2026)

Four dumps, 8388608 bytes each, zero beyond the first 8 KiB. Parsed by hand against
the AVB 1.0 header and descriptor layout.

| Image | Rollback index | Flags | Algorithm | Build |
|---|---|---|---|---|
| `vbmeta_a` | 22 | 0x0 | SHA256_RSA2048 | hal `W1VK36H.9-12-12-2/9e129`, sys `W1VK36M.9-12-12-2/4c9769`, patch 2026-09-01 |
| `vbmeta_system_a` | 22 | 0x0 | SHA256_RSA2048 | sys `W1VK36M.9-12-12-2/4c9769`, patch 2026-09-01 |
| `vbmeta_b` | 9 | 0x0 | SHA256_RSA2048 | hal `W1VK36H.9-12/1590d7` (boot patch 2024-05-05), sys `W1VK36M.9-12/aed7c`, vendor and product patch 2025-08-01 |
| `vbmeta_system_b` | 9 | 0x0 | SHA256_RSA2048 | sys `W1VK36M.9-12/aed7c`, patch 2025-08-01 |

- All four share one public key (520 bytes, SHA-1 `fd29248b78aa9d6427e8f569eda90be62b9fa0ee`).
- `vbmeta_a` and `vbmeta_b` each have hash descriptors for `boot`, `dtbo`, `init_boot`
  and `vendor_boot`, four hashtree descriptors, and a chain to `vbmeta_system` at
  rollback index location 2. `vbmeta_system_*` carries two hashtree descriptors.
- `boot_a` recomputes to the `vbmeta_a` `boot` digest
  `5dbfba0b62653b7dabc59cf7f3c0628e3cb6ed10fc0943c66697077a450daf17` (verified), so
  `boot_a` is the Motorola-signed image.
- The `init_boot` and `vendor_boot` dumps do not match their descriptors, as expected
  (Magisk and TWRP). `dtbo` was not dumped.
- Verification is not disabled in either slot, contrary to the root walkthrough.

## Collected 11/30/2026 (batch 2)

- cpuinfo `Features`: `fp asimd evtstrm aes pmull sha1 sha2 crc32 atomics fphp asimdhp cpuid asimdrdm lrcpc dcpop asimddp`.
- `.ko` count on the phone: 194 (`info4.txt`). `/vendor_dlkm/lib/modules` has 198 entries (earlier). The two figures are different counts, not reconciled.
- `modules.load.vendor_dlkm`: 157 lines (recomputed with `wc -l`).
- `dtbo_a`: 8388608 B; `sha256(salt ‖ first 250720 B)` equals the `vbmeta_a` dtbo digest. Verified stock, Motorola-signed.
- Slot `_b`:
  - `vendor_boot_b` is byte-identical to `vendor_boot_a` (SHA-256 `10fbe44a...a9d8`), so it is TWRP too. No stock `vendor_boot` exists in either slot.
  - `boot_b`: kernel 24996836 B, AVB footer, fingerprint `motorola/kansas_g_hal/kansas:13/W1VK36H.9-12/1590d7`, patch 2024-05-05.
  - `init_boot_b`: Magisk-patched (ramdisk 2792972 B vs 2797568 in `_a`; no autoboot string found).
- NFC/radio ODM manifests uploaded (`manifest_dn.xml` dual-SIM, `manifest_n.xml` single-SIM): `vendor.nxp.nxpnfc` 2.0, nfc 1.2, secure_element 1.2, radio ISap 1.2, AIDL radio slots. Not yet in `configs/vintf/`.

## Boost W1VKS36H.9-12-12 reference images (lolinet, extracted by range request, 11/30/2026)

Not committed (`.gitignore:13-14`). Pre-unlock firmware per the owner.

- Footer fingerprint `motorola/kansas_g_hal/kansas:13/W1VKS36H.9-12-12/29757`, patch 2026-07-01. Phone is `W1VK36H.9-12-12-2/9e129`, patch 2026-09-01.
- `vendor_boot`, `init_boot`, `dtbo`: `sha256(salt ‖ first N bytes)` does NOT match the `vbmeta_a` descriptors. Different build, so not verified stock for the phone. `boot.img` differs from `boot_a` only in the AVB footer and padding: the first 21569536 bytes (the kernel region hashed by both vbmeta files) are byte-identical, so the kernel is the same in both builds.
- Its `vendor_boot` is a real stock image: header v4, `dtb_size` 183159 (dtb byte-identical to TWRP's), lz4-legacy ramdisk 27593771 B.
- Its ramdisk cpio has `modules.load`, `modules.load.recovery` and about 196 `.ko` names (regex count, approximate). TWRP's platform ramdisk entry has zero. So the stock `vendor_boot` carries early modules; a Lineage `vendor_boot` build may need them (unverified: the TWRP image has none and the phone appears to boot with it).
- Usable as a module-list and layout reference. Not usable as a flash image.

## Boot state and slot `_b` (11/30/2026)

- Slot `_a` boot props: `ro.boot.flash.locked=1`, `ro.boot.vbmeta.device_state=locked`, `ro.boot.verifiedbootstate=green`, `ro.boot.veritymode=enforcing`, `ro.boot.vbmeta.digest=31791702...c410`, `avb_version` 1.3 (vbmeta 1.2).
- Slot `_b` was tried via the owner's boot slot switch and did NOT boot (bootloop, no warning screen); the owner returned to `_a`. The owner believes a wrong ROM was flashed there. The super metadata (below) explains the failure without any rollback check.
- `bootctl` is absent on the phone (`not found`), so slot flags cannot be read from Android.

## `super` metadata, first 1 MiB (parsed 11/30/2026, `super_head.bin`, not committed)

LP metadata v10.2, 3 metadata slots (identical), groups `default`, `main_a`, `main_b` (8352956416 each). Sizes in bytes:

| Partition | `_a` | `_b` |
|---|---|---|
| product | 4096765952 | 0 |
| system | 685568000 | 581763072 |
| system_dlkm | 348160 | 0 |
| system_ext | 642031616 | 0 |
| vendor | 553607168 | 0 |
| vendor_dlkm | 13795328 | 0 |

- Slot `_b` has only a `system_b`; `vendor_b`, `product_b`, `system_ext_b`, `vendor_dlkm_b`, `system_dlkm_b` are zero length. It cannot boot Android.
- `system_b` (581763072 B) is an unidentified image. The Boost `super` also ships a populated `system_b` (578514944 B) with every other `_b` partition empty, so a populated `system_b` alone is normal factory layout; the size difference means this one is not the Boost `system_b`. Its contents are unread.
- Consequence: slot `_b` is effectively unused. It is free for a Lineage install, but every `_b` logical partition must be flashed in fastbootd; there is no `_b` vendor to inherit.
