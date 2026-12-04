# General install (both slots)

Status: **not yet run end to end.** The scripts were tested offline against a fake
`fastboot` (sizes, call order, refusals). The images in this layout have not been booted.
Nothing here has been tried on another unit. A first attempt that flashed only the active
slot failed with "Not enough space for partition": slot A's stock `product` (3.8 GB) was
still in `super`. Both slots are flashed now, and slot A's stock system set is erased.

Lineage goes into slot A and slot B, so the phone boots it whichever slot is active.
Slot A keeps your own `vendor`, `vendor_dlkm`, `system_dlkm`, kernel and firmware. Slot B
gets a copy from your dump of slot A, because slot B's stock firmware is a mismatched older
set and does not boot.

## What this does not cover

- **Unlocking.** The images are flashed to a phone whose bootloader accepts them. The
  owner's has a patched `lk`; this repository ships none and explains no unlock. A phone
  without that cannot follow this document.
- **Other units.** XT2513-1, stock `W1VKS36H.9-12-12`, MT6835.

## Warnings

- **Slot A's stock Android is erased** (`system`, `system_ext`, `product`), and so is its
  root: `init_boot_a` becomes Lineage's and `vbmeta_a` is replaced by a verity-disabled
  copy of your own. This departs from `docs/protected-partitions.md`. Keep your dump and
  the stock firmware zip; they are the way back.
- **Writes protected partitions of slot B only** (`lk`, `tee`, `md1img`, `connsys_*` and
  the rest of the list in the script), copied from your own slot A. Nothing is written to
  slot A's firmware. Nothing comes from this repository.
- **`--wipe` erases `userdata`**, shared by both slots. First install needs it.
- Images are signed with the AOSP test keys.
- Use only a dump of your own phone.

## Steps

1. **Back up.** `scripts/backup-partitions.sh` (Termux, root) and keep the stock firmware
   zip.
2. **Get the images**: the four images and `SHA256SUMS.txt` from the release, or build
   (`README.md`, Building). Put them in one folder with `flash-general.sh` or
   `flash-general.bat`.
3. **Dump slot A**, phone in TWRP or running Android with root:
   ~~~
   scripts/dump-slot-a.sh  <folder>       (Linux, macOS, WSL, Git Bash)
   scripts\dump-slot-a.bat <folder>       (Windows)
   ~~~
   It checks every file's size against the partition and stops on a mismatch.
4. **Flash**, phone in the bootloader or fastbootd, `fastboot` on PATH:
   ~~~
   ./flash-general.sh  --dump <folder> --wipe
   flash-general.bat   <folder> --wipe
   ~~~
   It checks hashes, asks you to type YES, then: copies slot A's firmware set into slot B;
   flashes `init_boot` and a verity-disabled `vbmeta` on both slots; reboots to fastbootd;
   deletes and recreates `system`, `system_ext` and `product` on both slots at exact size;
   writes slot B's `vendor`, `vendor_dlkm` and `system_dlkm` from the dump. Any partition
   outside that list is refused by the shell script.
5. Read the `vbmeta` flags back; they must be non-zero. `fastboot reboot`. First boot takes
   3 to 5 minutes.

## Space

`super` is 8,355,053,568 bytes, group maximum 8,352,956,416. Per slot, raw:

| Image | Bytes | Free after flash |
|---|---|---|
| system | 1,423,441,920 | 512 MiB |
| system_ext | 589,967,360 | 128 MiB |
| product | 1,039,069,184 | 512 MiB |

Three images 3,052,478,464 per slot, two slots 6,104,956,928, plus two vendor sets of
567,750,656 = 7,240,458,240. Spare 1,112,498,176. Both slots with a 1 GiB `product`
reserve left only 38,723,584 spare, which is why `product` has 512 MiB. The images are
ext4 so zips flashed from recovery can write to them (erofs is read-only whatever its
size).

## GApps (optional, not part of the build)

The ROM ships no Google apps. Use **LiteGapps superlite** (arm64, 16.0) with
`scripts/install-gapps.sh`, which runs on the phone in TWRP and writes only the active slot.
Install again if you switch slots. `/tmp` is RAM and works when `/sdcard` is not decrypted.

~~~
adb push scripts/install-gapps.sh /tmp/
adb push LiteGapps-superlite-arm64-16.0-YYYYMMDD-official.zip /tmp/
adb shell sh /tmp/install-gapps.sh /tmp/LiteGapps-superlite-arm64-16.0-YYYYMMDD-official.zip
~~~

Its payload is about 271 MB into `/product` (GmsCore 176.6 MB, Phonesky 88.9 MB, two sync
adapters) plus about 1 MB into `/system_ext`; `/product` has 512 MiB free. Superlite only:
NikGapps core skipped GmsCore for lack of space on the old layout and left a Play Store
without Play services. The script stops before changing anything if space is short, and
checks afterwards that GmsCore, Phonesky and GoogleServicesFramework are all present.

## If it does not boot

Boot TWRP, then `scripts/pull-pstore.sh <dir>`. Read `console-ramoops-0` for init and
kernel lines and `pmsg-ramoops-0` (`strings -n 6`) for the logcat tail. pstore holds only
the last boot. Back to stock: restore your dump and the stock firmware zip.