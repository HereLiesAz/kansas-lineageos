# Known issues and unverified hardware

State on 12/04/2026, build `lineage_kansas-userdebug` 23.2. Observed on slot B with the earlier layout.

## Verified working

Boot to setup wizard, Wi-Fi, Bluetooth (owner, 12/04/2026).

## Not working or failing

- **A new screen-lock PIN does not save.** Cause unknown. No log yet. Candidates, none
  checked: the Trustonic gatekeeper/keymint path, SELinux denials. Next step: logcat
  during a PIN attempt (USB debugging) or pstore after a reboot.
- **eSIM does not work.** Lineage ships no eSIM profile manager (LPA), so nothing on the
  phone can add or manage a profile. Inferred, not checked in a log. The decided direction:
  no Google apps in this build. An open-source LPA installed as a privileged app is the
  option (not done, not decided).
- **Telephony beyond that, camera, audio, NFC, fingerprint, sensors:** not tested.

## Seen in the boot log, impact unknown

- `servicemanager`: "Could not find android.hardware.boot.IBootControl/default in the
  VINTF manifest" (caller `vold`).
- SELinux denials with no device policy: `batt_health` reading `default_prop`,
  `system_suspend` reading sysfs, `vold_prepare_subdirs` `relabelfrom` on
  `checkin_data_file`. Expect more until a device sepolicy exists.
- `connsys` firmware is identical in both slots; nothing to flash for Wi-Fi/BT.

## Build

- **Proper HIDL build.** `device.mk` sets `PRODUCT_HIDL_ENABLED` and adds
  `hwservicemanager`, `android.hidl.allocator@1.0-service`, `android.hidl.memory@1.0-impl`.
  State: verified, see "HIDL build status" below.
- **Shared Lineage edit.** `patches/device_lineage_sepolicy-drop-duplicate-camera-aux-packagelist.patch`
  edits a repository outside this one and is lost by `repo sync`. Rerun
  `scripts/apply-patches.sh`.
- Soong analysis of this tree needs more than 12 GB of RAM at times; a second run with
  other WSL processes stopped finished where the first stalled for two hours.
## HIDL build status (verified 12/04/2026)

A full build of this tree (`lunch lineage_kansas-bp4a-userdebug`, `m systemimage systemextimage`,
exit 0, 1:57:58) with the `device.mk` HIDL block produces
`system_ext/bin/hwservicemanager`, `system_ext/bin/hw/android.hidl.allocator@1.0-service`
and their init rc / vintf files inside `system_ext.img` (erofs mounted and listed).
The rebuilt images have not been booted yet; the booted image was the hand-patched one.

## ext4 system, system_ext and product (12/04/2026)

`system`, `system_ext` and `product` were erofs, copied from stock's format; erofs is
read-only whatever the partition size. All three are now ext4 with reserved free space
(512 MiB, 128 MiB, 512 MiB). `system` must be ext4 because GApps installers (LiteGapps,
12/04/2026) abort when `/system` will not mount read-write. The first layout (164, 16, 16
MiB) fit slot B alone. The install writes one fresh `super` for both slots, so no stock
`product` is left in it. Sizes: `docs/install-general.md`. Not booted in this
layout yet. No Google apps are part of this build.

## Factory reset protection after `fastboot -w`

`fastboot -w` leaves the `frp` partition alone. If it holds an account lock from the
stock slot, the package installer refuses every install ("Can't install packages while
in secure FRP"; `PackageInstallerSession.java:2579` reads
`PersistentDataBlockManager.isFactoryResetProtectionActive()`). The global setting
`secure_frp_mode` is not what it checks. Bootloader `fastboot erase frp` was refused
on this device ("erase permission denied"); zeroing the 1 MiB partition from TWRP is the
route to try. The PIN failure does not share this cause.

## Screen lock refused (12/04/2026)

`locksettings set-pin` failed because the Trustonic gatekeeper could not persist its
storage: `mobicore` (TeeMcDaemon) has only read on `mnt_vendor_trustlet_file`
(`/mnt/vendor/tzapp`, partition `tzapp_a`) and the stock image has no `TbStorage` there.
Fix: create `/mnt/vendor/tzapp/TbStorage` from TWRP, labelled `mobicore_data_file`
(rights granted in stock `vendor_sepolicy.cil`). Verified on slot a: set-pin succeeded and the
SID became non-zero, label intact after reboot. Slot b and a full reflash are untested.
`tzapp` is never written by the flash script. Steps in `install-general.md`.

## Fingerprint: Goodix trustlet missing (12/06/2026)

Enrollment failed because the Goodix HAL could not open its trustlet:
`TeeMcDaemon: Cannot open trustlet mnt/vendor/tzapp/05060000000000000000000000000000.tabin`,
then `TEEC_OpenSession returned ITEM_NOT_FOUND (0xffff0008)`, "open goodix hal failed", and
`init.oem.fingerprint2.sh` set `vendor.hw.fingerprint.status` to `fail` and killed the HAL
after about 190 ms. The daemon only searches `/mnt/vendor/tzapp`. On this phone that filesystem is
about 10 MB and lacks the two large `.tabin` files (6.2 MB and 1.7 MB) that the dump's
16 MiB `tzapp` has. Identical copies are in `/vendor/app/mcRegistry`.
Fix: symlink both from `tzapp_a` (no space used), owner `system`, label
`mnt_vendor_trustlet_file`. Verified on slot a: status `ok`, HAL alive, 0 HAL deaths, sensor
provider registered, after a reboot. Enrollment itself not yet verified. Done by the TWRP step in
`scripts/release/flash.sh` (`twrp-phase.device.sh`). The module `goodix_fps_tee` can be loaded once per boot (its remove path
leaks a sysfs group), so manual retests need a reboot.

## GApps (12/04/2026)

Not part of the build; user-installed from TWRP. Findings:

- NikGapps core (20250716) skipped GmsCore ("no space is left") but installed Phonesky
  and GoogleServicesFramework, leaving Play Store without Play services. A boot with
  that state hung; no log of the hang exists, so the cause is not confirmed.
- An earlier boot logged system_server `Unknown source permission
  com.google.android.gms.permission.ACTIVITY_RECOGNITION in static permissions` and
  duplicate permission declarations.
- LiteGapps superlite needs about 271 MB in `/product` and about 1.1 MB in `/system_ext`
  and aborts with "Insufficient space on product" otherwise. The old layout left about
  16 MB free in `product`; the both-slot layout leaves 512 MiB. Not yet tried on it.
- A leftover `/system/addon.d/27-litegapps.sh` may remain on `system_b` from a failed run.
- `scripts/install-gapps.sh` checks slot, name and free space before `twrp install`, and
  verifies GmsCore, Phonesky and GoogleServicesFramework after.
