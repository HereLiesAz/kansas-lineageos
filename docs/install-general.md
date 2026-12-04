# General install (active slot)

Status: **not yet run end to end.** The script's size parsing and its refuse-list were
tested offline; the images in this layout have not been built natively or booted.
Nothing here has been tried on another unit.

This replaces Android on your active slot. Unlike `docs/install-slot-b.md` it needs no
second slot, copies no firmware, and keeps your phone's own `vendor`, `vendor_dlkm`,
`system_dlkm`, kernel, modem and bootloader exactly as they are. It writes five things:
`system`, `system_ext`, `product`, `init_boot` and `vbmeta` of the active slot.

## Warnings

- **Your stock Android on that slot is gone**, and so is its root. Keep a backup
  (`scripts/backup-partitions.sh`) and your stock firmware zip.
- **`-Wipe` erases `userdata`.** It is needed on first install.
- The phone must already be unlocked in the way the install assumes (a bootloader that
  accepts these images; the owner's has a patched `lk`). This repository does not unlock
  anything.
- Images are signed with the AOSP test keys.
- `vbmeta` is flashed from **your own** stock dump with verity disabled. Never use one
  from anyone else.

## Steps

1. Take the four images and `SHA256SUMS.txt` from the release into one folder with
   `scripts/flash-general.ps1`.
2. Dump your own `vbmeta` for the active slot (TWRP or root), for example
   `vbmeta_a.img`.
3. Boot to fastboot, then run:
   ~~~
   .\flash-general.ps1 -Vbmeta C:\path\vbmeta_a.img -Wipe
   ~~~
   The script checks hashes, reads the active slot, enters fastbootd, deletes and
   recreates `system_ext` and `product` at their exact sizes, flashes the three
   images, flashes `init_boot`, and flashes `vbmeta` with `--disable-verity`. It refuses
   any other partition, any partition of the other slot, and every protected one.
4. Read the vbmeta flags back; they must be non-zero. Then `fastboot reboot`. First boot
   takes 3 to 5 minutes.

## Space

`BoardConfig.mk` leaves 512 MiB free in `system`, 128 MiB in `system_ext` and 1 GiB in
`product`, so zips flashed from recovery can write to them. See "GApps" in
`docs/install-slot-b.md` for the optional LiteGapps flow (`scripts/install-gapps.sh`);
its space check was written for slot B and should pass with this layout.
