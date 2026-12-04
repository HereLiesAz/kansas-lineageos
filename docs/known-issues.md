# Known issues and unverified hardware

State on 12/04/2026, build `lineage_kansas-userdebug` 23.2, slot B.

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
  State: see the note at the end of this file; until it is confirmed, use
  `scripts/patch-system-ext-hidl.sh`.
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
`scripts/patch-system-ext-hidl.sh` is therefore only a fallback for trees without that block.
The rebuilt images have not been booted yet; the booted image was the hand-patched one.

## ext4 system_ext and product (12/04/2026)

`system`, `system_ext` and `product` were erofs, copied from stock's format; erofs is
read-only whatever the partition size. All three are now ext4 with reserved free space
(164 MiB, 16 MiB, 16 MiB). `system` must be ext4 because GApps installers (LiteGapps,
12/04/2026) abort when `/system` will not mount read-write. A first attempt with 256-512 MiB
reserves did not fit in `super` (slot A's stock `product` takes 3.8 GB). About 150 MB is free
in `system` and about 16 MB in each of the others. Not booted yet. No Google apps are part
of this build.

## Factory reset protection after `fastboot -w`

`fastboot -w` leaves the `frp` partition alone. If it holds an account lock from the
stock slot, the package installer refuses every install ("Can't install packages while
in secure FRP"; `PackageInstallerSession.java:2579` reads
`PersistentDataBlockManager.isFactoryResetProtectionActive()`). The global setting
`secure_frp_mode` is not what it checks. Bootloader `fastboot erase frp` was refused
on this device ("erase permission denied"); zeroing the 1 MiB partition from TWRP is the
route to try. Whether the PIN failure shares this cause is untested.

## GApps on slot B (12/04/2026)

Not part of the build; user-installed from TWRP. Findings:

- NikGapps core (20250716) skipped GmsCore ("no space is left") but installed Phonesky
  and GoogleServicesFramework, leaving Play Store without Play services. A boot with
  that state hung; no log of the hang exists, so the cause is not confirmed.
- An earlier boot logged system_server `Unknown source permission
  com.google.android.gms.permission.ACTIVITY_RECOGNITION in static permissions` and
  duplicate permission declarations.
- LiteGapps superlite needs about 271 MB in `/product` and about 1.1 MB in `/system_ext`
  and aborts with "Insufficient space on product" otherwise. `product` has about 16 MB
  free. Fitting it takes about 290 MB free in `product` (about 125 MB of apps removed
  from the build); not done, not decided.
- A leftover `/system/addon.d/27-litegapps.sh` may remain on `system_b` from a failed run.
- `scripts/install-gapps.sh` checks slot, name and free space before `twrp install`, and
  verifies GmsCore, Phonesky and GoogleServicesFramework after.
