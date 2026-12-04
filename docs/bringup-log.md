# Bring-up log: slot B boot, 12/04/2026

How the Lineage build went from a Motorola-splash loop to booting on slot `_b` of the
owner's XT2513-1. Each finding lists the evidence and the fix. Evidence is pstore
(`/sys/fs/pstore`, read from TWRP with `scripts/pull-pstore.sh`); it holds only the
previous boot, so pull it before booting again.

## Method

- The bootloader chain (`lk`, AVB) was not the cause. The loop was kernel/init level.
- The kernel limits `/dev/kmsg` writes from userspace to 10 lines per 5 s, which hid
  init's error lines. Setting `printk.devkmsg=on` in the `vendor_boot` header cmdline
  (vendor_boot v4: magic `VNDRBOOT`, cmdline field 2048 bytes at offset 28) made them
  visible. The boot header's own cmdline is empty. This is a debugging aid, not part of
  the install.
- The kernel and stock vendor are unchanged throughout. Only `system`, `system_ext`,
  `product` (and `init_boot_b`, `vbmeta_b`) differ from slot A.

## Ruled out

- **vbmeta as the loop's cause.** The loop appeared with vbmeta flags 0, 1 and 3, and its
  failure point moved as other faults were fixed. With flags 0, stock `vbmeta_a` carries
  a hashtree descriptor for stock `product`; Lineage's images have no AVB footers, so
  init logged dm-verity "Hash device is too small". Flags 1 (`--disable-verity`) make
  init skip hashtree setup and mount plain. That is why the install flashes `vbmeta_b`
  with verity disabled (`docs/install-slot-b.md`). It is necessary, not sufficient.
- Missing vendor libraries: a scan of every vendor ELF's NEEDED entries found no real gap
  against Lineage's system plus the vndk v33 APEX (162 libraries, identical in A and B).
- SELinux policy compilation: init compiled and loaded the policy on slot B.

## Findings

1. **`/metadata` missing from the system root.** First-stage init's `SwitchRoot('/system')`
   moves the `/metadata` mount into the new root, which must contain the mount point. The
   build creates it only when `BOARD_USES_METADATA_PARTITION` is set
   (`system/core/rootdir/create_root_structure.mk:72`). Log: init aborts, "Unable to move
   mount at '/metadata'", then reboot to bootloader. Fix:
   `BOARD_USES_METADATA_PARTITION := true` in `BoardConfig.mk`.
2. **Duplicate property context.** Second-stage init aborted with "Unable to serialize
   property contexts: Duplicate prefix match detected for 'vendor.camera.aux.packagelist'".
   Lineage's `device/lineage/sepolicy/common/private/property_contexts` defines
   `vendor.camera.aux.packagelist`, and the stock vendor defines it too. Fix: drop
   Lineage's line (`patches/device_lineage_sepolicy-drop-duplicate-camera-aux-packagelist.patch`,
   `scripts/apply-patches.sh`). A scan of plat, system_ext, product and the stock vendor
   property_contexts found no other duplicate after the fix.
3. **No `hwservicemanager`.** `PRODUCT_SHIPPING_API_LEVEL := 35` makes the build skip
   `hwservicemanager` and the HIDL allocator service
   (`build/make/target/product/base_system_ext.mk:30-33` installs them only for level 34
   or lower). The stock vendor is Android 13 and HIDL, so every HAL waited. Log:
   `HidlServiceManagement: Waited for hwservicemanager.ready for a second` repeating,
   `/system/bin/hwservicemanager` a dangling symlink. The wait also kept `on boot` from
   being reached, so `wmt_drv.ko` was never inserted and `/dev/wmtdetect` never appeared
   (the `wmt_launcher` retry spam). Fix: `PRODUCT_HIDL_ENABLED := true` plus
   `hwservicemanager`, `android.hidl.allocator@1.0-service`,
   `android.hidl.memory@1.0-impl` in `PRODUCT_PACKAGES` (`device.mk`;
   `build/make/core/product.mk:325-330`, `soong_config.mk:684-689`). The first boot that got
   past this used stock's own binaries injected into `system_ext`
   (`scripts/patch-system-ext-hidl.sh`); see `docs/known-issues.md` for whether the build
   now produces them.
4. **Dirty `/data` triggered a factory-reset reboot.** With slot A's old `/data` still in
   place the system booted fully, then `com.android.phone` crashed repeatedly
   (`/data/user_de/0/com.android.providers.telephony/databases` missing, "mkdir failed:
   ENOENT"), and system_server requested `reboot,recovery`. The log also shows
   `vold_prepare_subdirs` denied `relabelfrom` on `checkin_data_file`, a Motorola type
   Lineage's policy does not know. Fix: `fastboot -w` before first boot. `userdata` is
   shared with slot A, so this wipes A's data too.
5. **erofs `system` blocked GApps installers.** LiteGapps aborted "Could not mount
   /system R/W": erofs is read-only whatever the partition size. Fix: ext4 `system`,
   `system_ext`, `product` with reserved free space (`BoardConfig.mk`; sizes fixed by
   slot A's 3.8 GB stock `product`, which leaves 2,069,151,744 B for the three in slot
   B's `super` room). See `docs/known-issues.md`.

## Not part of the fix

- `connsys_*_b` were thought stale; they are byte-identical to `_a`. Wi-Fi works with
  them as they are.
- The patched `vendor_boot_b` (`printk.devkmsg=on`) was left in place by the owner; it is
  not needed to boot.