# Kernel: NetHunter on the kansas GKI kernel

The stock kernel is `5.15.189-android13-8-00018-g9c82b71884fd-ab14885418`.
The `android13-5.15` suffix indicates a Generic Kernel Image (inferred). Motorola
and MediaTek drivers load as vendor modules from `vendor_boot` and `vendor_dlkm`.

## Stages

1. First boot with the stock kernel: stock `boot`, `init_boot` and `vendor_boot`
   (extracted from factory firmware for `W1VK36H.9-12-12-2`; the dumped
   `vendor_boot_a` is TWRP and is not a stock source) with a Lineage `system`.
   No kernel work yet.
2. NetHunter kernel: USB gadget HID is already built into the stock kernel
   (`USB_F_HID`, `USB_CONFIGFS_F_HID`). RNDIS ships as the vendor module
   `mtk_usb_f_rndis.ko`. the GKI core has `CONFIG_CFG80211` unset, but `cfg80211` and
   `mac80211` are loaded as vendor modules (verified with `lsmod`). USB Wi-Fi
   adapter drivers can be built out-of-tree as modules against them. Unverified:
   that the stock `mac80211` allows monitor mode and injection, and that
   `MODVERSIONS` CRCs and `TRIM_UNUSED_KSYMS` permit it.

## Open risk (unverified)

The stock kernel has `MODVERSIONS=y` and `TRIM_UNUSED_KSYMS=y`, so out-of-tree
modules can only use symbols the kernel still exports (inferred, not tested).
Changing the generic kernel can change the kernel module interface (KMI) that
Motorola's prebuilt vendor modules were built against, and they would then fail
to load. Preferred approach: build the NetHunter pieces as separate modules and
leave the GKI image alone. Whether that covers everything NetHunter needs is not
yet checked.

Kali's kernel project had an open question about GKI (5.10+) support. Check its
current state before starting.

## Needed

- Kernel and vendor-module source matching build `W1VK36H.9-12-12-2`
  (Motorola publishes MediaTek kernel source under `MotorolaMobilityLLC/kernel-mtk`;
  a tag for kansas is not confirmed).
- A USB Wi-Fi adapter with a supported chipset. The onboard MediaTek Wi-Fi is not
  expected to support injection (assumption).

## References

- Kali NetHunter kernel builder: `kali-nethunter-kernel-builder` on Kali's GitLab.
- Porting guide: kali.org/docs/nethunter/porting-nethunter-kernel-builder
