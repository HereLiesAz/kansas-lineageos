# Kernel: reuse the stock kansas kernel

Scope is LineageOS only.

The stock kernel is `5.15.189-android13-8-00018-g9c82b71884fd-ab14885418`.
`boot_a` carries it: header v4, `ramdisk_size` 0, a gzip kernel of 21548278 bytes
that decompresses to 47512064 bytes. The version string in the decompressed image
matches the running kernel (verified 11/30/2026). Motorola and MediaTek drivers
load as vendor modules from `vendor_boot` and `vendor_dlkm`.

## Why no kernel build

Motorola has published no source for this build. The newest kansas refs on
`MotorolaMobilityLLC/kernel-mtk` are branch `android-16-release-w1vks36h.9-12-9-8-5`
and tag `MMI-W1VKS36H.9-12-9-8-5` (`git ls-remote`, 11/30/2026). Nothing names
`W1VK36H.9-12-12-2`. A rebuilt kernel could also break the module interface
(KMI) that Motorola's prebuilt vendor modules need (`MODVERSIONS=y`,
`TRIM_UNUSED_KSYMS=y`). So the plan ships the stock kernel unchanged.

## Verified: `boot_a` is self-consistent stock

`vbmeta_a` is Motorola-signed and holds the same `boot` digest, and `boot_a` recomputes
to it (11/30/2026). So `boot_a` is the signed stock image, not only self-consistent.
The AVB hash descriptor in the `boot_a` footer records
`5dbfba0b62653b7dabc59cf7f3c0628e3cb6ed10fc0943c66697077a450daf17`. Recomputed as
`sha256(salt || first 21569536 bytes)`, it matches. The kernel string matches
`uname`, and the image contains no `magisk` marker. A footer can be regenerated, so
this shows the image is intact and unpatched, not that Motorola signed it.

## Stages

1. Prebuilt kernel. Point the device tree at the kernel extracted from `boot_a`,
   or leave `boot` out of the package and keep the stock one. Take the `vendor_dlkm`
   modules from the live phone, not from firmware. The variable name
   `TARGET_FORCE_PREBUILT_KERNEL` comes from the research report's description of
   the nevada tree; that tree has not been opened here. Do not commit the kernel
   or any module. `*.img` and `*.bin` are ignored at `.gitignore:13-14`; an
   extracted kernel file is not covered.
2. First boot: Lineage `system`, `system_ext` and `product` on the stock kernel,
   stock `vendor`, `vendor_dlkm`, `vendor_boot` and `init_boot`. Not yet tried.
3. Only if stage 2 fails on a kernel-level gap: reconsider a build. Needs source
   for the right build (not published) and 32 GB RAM plus swap and about 400 GB
   disk for a Lineage 23.2 tree, per the research report.

## Open items (unverified)

- Whether Lineage 23.2 `system` boots on the stock Android 13 vendor and this
  kernel.
- Whether the stock `vendor_boot` is needed unmodified, given it currently holds
  TWRP (see `docs/protected-partitions.md`).
- `vendor_dlkm` filesystem type and module load order.
