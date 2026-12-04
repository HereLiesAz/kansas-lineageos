# Install on slot B (verified on hardware, 12/04/2026)

Legacy dual-boot flow. For a normal install see `docs/install-general.md`. The current
`BoardConfig.mk` layout (3.59 GB of images) does not fit slot B's 2.64 GB of room in
`super`; this flow needs the old reserves (164 MiB, 16 MiB, 16 MiB).

This is the procedure that booted Lineage 23.2 on the owner's XT2513-1 (stock
`W1VKS36H.9-12-12`, patched `lk`). It installs into slot `_b` and leaves slot `_a` stock.
Read the warnings first.

## Warnings

- **`userdata` is shared by both slots.** Step 8 (`fastboot -w`) erases it for A as well.
  It was needed: booting B on A's old `/data` ended in a factory-reset reboot
  (`docs/bringup-log.md`, finding 4).
- **Step 3 writes protected partitions, to the `_b` slot only.** `flash-slot-b.ps1`
  copies `lk`, `tee`, `md1img`, `scp`, `sspm`, `mcupm`, `gz`, `dpm`, `vcp`, `spmfw`,
  `connsys_*` and others from your own slot A into `_b`, because this phone's `_b` was an
  older, mismatched set (`docs/stock-layout.md`). `docs/protected-partitions.md` says never
  to flash these from this repository. The copies come from your own phone, never from this
  repository, and never touch `_a`. If you do not want that, do not run step 3; whether
  Lineage boots without it is untested.
- Nothing here has been tried on another unit. Keep a full backup
  (`scripts/backup-partitions.sh`) and the stock firmware zip.
- `*.img` is gitignored. Never commit dumps (`.gitignore`).

## Verified steps

1. **Build** (`README.md`, Building). You need `system.img`, `system_ext.img`,
   `product.img` and `init_boot.img` from `out/target/product/kansas/`. Run
   `scripts/apply-patches.sh <tree>` after every `repo sync`, before building.
2. **Dump slot A** from the running phone with root (`scripts/dump-slot-a.ps1`; edit its
   `$root`). It writes the physical partitions plus `vendor_a`, `vendor_dlkm_a` and
   `system_dlkm_a` to `a-dump\`.
3. **Flash slot B.** Put the build images in `lineage\`, write a `SHA256SUMS.txt`, then run
   `scripts/flash-slot-b.ps1` from the folder that holds `a-dump\` and `lineage\`. It
   verifies hashes, flashes the `_b` copies from slot A, switches to fastbootd and flashes
   `vendor`, `vendor_dlkm`, `system_dlkm` (from A) and `system`, `system_ext`, `product`
   (Lineage). It refuses any target not ending in `_b`. It does not activate B unless told.
4. **Make verity not apply.** Flash stock `vbmeta_a` into `vbmeta_b` with verity disabled
   (this sets flags 1; `fastboot --help` for the option):
   ~~~
   fastboot --disable-verity flash vbmeta_b a-dump\vbmeta_a.img
   ~~~
   Without it init fails dm-verity on the Lineage `product` ("Hash device is too small").
   Read the flags back and check they are non-zero before booting.
5. **`init_boot_b`:** flash the Lineage-built `init_boot.img`. This is what booted; a
   Magisk `init_boot` on B with this build is untested.
6. **Logical partition sizes.** Lineage's images are larger or smaller than the copied
   layout. In fastbootd, for each of `system_b`, `system_ext_b`, `product_b`:
   ~~~
   fastboot resize-logical-partition system_ext_b <size of the image in bytes>
   fastboot flash system_ext_b system_ext.img
   ~~~
   `system`, `system_ext` and `product` are ext4 with reserved free space (164 MiB, 16 MiB
   and 16 MiB, `BoardConfig.mk`), so zips flashed from recovery can write to them; GApps
   installers abort when `/system` will not mount read-write. Slot B has 2636902400 bytes in
   `super` (`lpdump` in TWRP); larger reserves do not fit and `create-logical-partition`
   fails with "Not enough space for partition". ext4 images are Android sparse images: the
   partition size is the unsparsed size (`simg2img image.img raw.img`, then the byte size of
   `raw.img`). Sizes of the 12/04/2026 layout: system 1058496512, system_ext 472518656,
   product 518905856 (19230720 spare). Delete `system_ext_b` and `product_b`, flash
   `system_b` (it grows), then create `system_ext_b` and `product_b`.
   vendor, vendor_dlkm and system_dlkm stay erofs (copied from slot A).
   If a flash fails with `remote: 'No such file or directory'` (seen on `system_ext_b`
   after a resize, also after rebooting fastbootd), the partition was left read-only in
   group `main_b`. Recreate it, then flash. This deletes only that partition:
   ~~~
   fastboot delete-logical-partition system_ext_b
   fastboot create-logical-partition system_ext_b <size of the image in bytes>
   fastboot flash system_ext_b system_ext.img
   ~~~
7. **HIDL.** The `system_ext` image must contain `hwservicemanager`
   (`docs/bringup-log.md`, finding 3). If your build does not, patch it from your own
   slot A (phone in TWRP):
   ~~~
   scripts/pull-stock-hidl.sh stock_hidl
   scripts/patch-system-ext-hidl.sh <tree> stock_hidl out
   ~~~
   and flash `out/system_ext.img` as in step 6 (it is a little bigger than the plain build;
   resize first).
8. **Wipe and boot.**
   ~~~
   fastboot -w
   fastboot --set-active=b
   fastboot reboot
   ~~~
   `fastboot -w` reports "not automatically formatting"; the vendor fstab marks `/data`
   and `/metadata` `formattable`, so first boot formats them. Allow 3 to 5 minutes before
   the boot animation.
9. **Back to stock any time:** from fastboot, `fastboot --set-active=a`.

## If it does not boot

Boot TWRP (the TWRP in `vendor_boot` is the recovery on both slots), then
`scripts/pull-pstore.sh <dir>`. Read `console-ramoops-0` for init and kernel lines and
`pmsg-ramoops-0` (`strings -n 6`) for the logcat tail. pstore holds only the last boot.
Add `printk.devkmsg=on` to the `vendor_boot` header cmdline to see init's error lines
(`docs/bringup-log.md`, Method).

## Verified on this build

Boots to the Lineage setup wizard on slot B. Wi-Fi and Bluetooth work. Everything else is
unverified: see `docs/known-issues.md`.

## GApps (optional, not part of the build)

The ROM ships no Google apps. If you want them, use **LiteGapps superlite** (arm64, 16.0).
The script runs on the phone, in TWRP on slot B. Push it and the zip, then run it:

~~~
adb push scripts/install-gapps.sh /tmp/
adb push LiteGapps-superlite-arm64-16.0-YYYYMMDD-official.zip /tmp/
adb shell sh /tmp/install-gapps.sh /tmp/LiteGapps-superlite-arm64-16.0-YYYYMMDD-official.zip
~~~

`/tmp` is RAM and works when `/sdcard` is not decrypted.

Superlite only. Its payload is about 271 MB into `/product` (GmsCore 176.6 MB, Phonesky
88.9 MB, two sync adapters) plus about 1 MB into `/system_ext`. The other variants (user,
pixel) are larger. NikGapps core skipped GmsCore for lack of space (12/04/2026) and left a Play
Store without Play services; the boot then hung (cause not confirmed, no log of the hang). The script stops before changing anything if
`/product` has less than about 270 MB free, and after installing it checks that GmsCore,
Phonesky and GoogleServicesFramework are all present.

The layout in this document leaves 16 MB free in `/product`, so the script stops there until the
build is resized (about 290 MB free in `/product`, which needs about 125 MB of apps removed from
the build). Open item: that resize has not been done.

