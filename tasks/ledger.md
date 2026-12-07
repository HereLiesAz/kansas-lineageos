# Ledger: what happened and what was done

Everything that must end up in the release (zip, scripts, docs, XDA post). Tick only when the
file is changed and verified. Newest decisions at the bottom of each section.

## Findings (12/06/2026)

- Fingerprint failure root cause: `TeeMcDaemon: Cannot open trustlet mnt/vendor/tzapp/05060000000000000000000000000000.tabin`
  -> `TEEC_OpenSession ITEM_NOT_FOUND` -> HAL "open goodix hal failed" -> status `fail` -> init kills HAL (~190 ms).
  Found with a perfetto boot trace (ftrace syscalls + signal_generate + android.log).
- The phone's `tzapp` fs is ~10 MB and lacks the two large trustlets (6.2 MB, 1.7 MB); the dump's 16 MiB one had them.
  Copies are in `/vendor/app/mcRegistry`. Fix: symlinks in `tzapp_a`, owner system, label `mnt_vendor_trustlet_file`.
  Verified live on slot A after reboot: status `ok`, `/dev/goodix_fp`, HAL 0 deaths. Enrollment NOT yet verified.
- Old XDA text said the fix was deleting backup files from tzapp and that dump was needed. Wrong. Remove.
- Not the cause (ruled out): resize, GApps, vendor image (identical to dump), dump `tee`, SELinux, vintf, data dirs.
- `goodix_fps_tee` module: only the first load per boot is valid (remove path leaks a sysfs group).
- USB drops during debugging were a Type-C/cable flap, unrelated to the HAL.
- Earlier work (previous segments): firmware flow replaced the dump flow; TbStorage + frp zero in TWRP phase;
  NikGapps: product_a fills completely with stock/full; users who resize must shrink slot B.

## Findings (12/06/2026, inodes and release)

- Inode exhaustion root cause: `build_image.py` shrinks `extfs_inode_count` to used+0.2% after pass 1 and discards
  `BOARD_*IMAGE_EXTFS_INODE_COUNT`. Host `build_image` is a zipapp with an embedded .pyc, so editing the tree has no effect.
  Fix: `scripts/release/build-images.sh` runs a patched releasetools copy. `verify-images.sh` checks `dumpe2fs`.
- Results: release-new fails (2816/3680/640 inodes); rel3 passes (16544/8240/8192; free 13739/4630/7597); rel4 = script validation.
- GApps (NikGapps omni, user-supplied, never shipped) failed ENOSPC on release-new; installed on rel3 with 8 packages set to 0.
- Gboard: Settings activity crashes; setup-wizard absence unexplained; PixelBoard 1.3.9 installed and shows.
- Release: `D:\kansas-personal-b\release-final\kansas-lineage-23.2-20261206-UNOFFICIAL.zip`, 955,330,895 B,
  SHA-256 67d4db7c80a32821ab85512014751ee1d3f1dbff5804012827fe08e1cb441d0b. Images are rel3. No GApps inside.
- XDA post mentions no GApps (user instruction). Not posted.

## Done

- [x] `scripts/flash-firmware.sh`: TWRP step adds the trustlet symlinks (superseded by `scripts/release/flash.sh`).
- [x] `docs/known-issues.md`: section "Fingerprint: Goodix trustlet missing (12/06/2026)".
- [x] `docs/install-general.md`: TWRP step text mentions the symlinks (rewrite pending below).
- [x] `scripts/release/build-super.sh`, `scripts/release/twrp-phase.device.sh` written.

## To do (release)

- [x] `scripts/release/flash.sh` and `flash.bat`: one y/n prompt, reboot to bootloader from adb, build super, flash both slots,
      TWRP phase, end in TWRP (for GApps).
- [x] Remove the dump-based `flash-all.*`, `flash-general.*`, `dump-slot-a.*`, `fix-fingerprint.*`, `fix-tzapp.device.sh`;
      `git mv scripts/flash-firmware.sh` into release; fix every reference (README, docs).
- [x] Ship `twrp_vendor_boot.img` (committed prebuilt) in the zip, credit RomLord.
- [x] Rebuild zip, new SHA-256, update `docs/xda-post.bbcode` (hash, install steps, remove dump/TWRP-first/fix text, add
      firmware requirement, slot A only, GApps from TWRP, tested-state wording).
- [x] Docs: `install-general.md` rewrite; note slot B shrink for resizers; NikGapps product fills.
- [ ] Flash the phone with the new script (flash.bat run end to end once; images flashed via fastbootd this session). Fingerprint enrollment unverified.
- [ ] Commit (with invariants quoted, `git status`), push via Windows `gh`.

## Open (not part of this release)

- Enroll a finger and confirm; mobile_data was 0; VoLTE/IMS, NFC unconfirmed; `vendor.ril.capctrl_loaded` denial;
  GSF APK not in NikGapps; Evolution X port (`~/android/evox`); stale `.gitignore` TWRP comment;
  `scripts/install-gapps.sh` superlite-specific; XDA download link `[TODO]` (do not post); `_to_delete` purge needs user say-so.