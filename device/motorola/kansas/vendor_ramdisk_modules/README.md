# vendor_ramdisk_modules

The 195 early-boot kernel modules from the vendor ramdisk of the stock `vendor_boot`
(XT2513-1 KANSAS BOOST `W1VKS36H.9-12-12`), plus its `modules.load` (174 entries, first
stage order) and `modules.load.recovery` (189). `BoardConfig.mk` puts them in the Lineage
`vendor_boot` ramdisk.

- Built for kernel `5.15.189-android13-8-gc04ddfdd803a` (vermagic). They load only on the
  matching stock kernel in `prebuilts/Image.gz`.
- Every module declares a GPL license (`GPL v2` 101, `GPL` 92, `Dual BSD/GPL` 2; read from
  `.modinfo`, 12/03/2026). Corresponding source is Motorola's kernel repository,
  `MotorolaMobilityLLC/kernel-mtk`. Its newest kansas tag, `MMI-W1VKS36H.9-12-9-8-5`, is not
  this build ([kernel/README.md](../../../kernel/README.md)); matching source is unpublished.
- Files are byte-for-byte as extracted from the firmware ramdisk.
