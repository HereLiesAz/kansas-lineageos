#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/motorola/kansas

# Architecture: 64-bit only (ro.product.cpu.abilist = arm64-v8a, 32-bit lists empty)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
# /proc/cpuinfo (11/30/2026): implementer 0x41, 2 cores part 0xd0b (Cortex-A76),
# 6 cores part 0xd05 (Cortex-A55). The a76 choice mirrors the nevada MT6835 tree.
TARGET_CPU_VARIANT := cortex-a76
# Features (11/30/2026): fp asimd aes pmull sha1 sha2 crc32 atomics fphp asimdhp
# cpuid asimdrdm lrcpc dcpop asimddp. asimddp = dotprod, so armv8-2a-dotprod.

# Platform (ro.board.platform = mt6835, ro.product.board = kansas)
TARGET_BOARD_PLATFORM := mt6835
TARGET_BOOTLOADER_BOARD_NAME := kansas

# A/B (ro.boot.slot_suffix = _a). lpdump header flags: virtual_ab_device.
# Virtual A/B itself is inherited in device.mk.
AB_OTA_UPDATER := true
# vbmeta and vbmeta_system are deliberately absent. The dumps (11/30/2026) show stock,
# Motorola-signed images with flags 0x0 (verification NOT disabled) and rollback
# indexes 22 in slot _a and 9 in slot _b. A Lineage vbmeta would break that chain and
# could carry a lower rollback index (docs/protected-partitions.md). lk, md1img and the identity partitions are
# never listed either. init_boot is absent too: the owner's image carries Magisk 31.1
# and a custom charger-autoboot script that an OTA would erase.
# TODO: confirm Lineage boots on the stock init_boot ramdisk (not tested).
# Install model: Lineage system on the stock vendor (README.md). The OTA payload
# carries only the three partitions Lineage owns. boot, dtbo, vendor, vendor_dlkm and
# system_dlkm stay stock and are never written. vendor_boot is not flashed in the
# default install (TWRP stays); flashing the Lineage one is the opt-in (README.md).
AB_OTA_PARTITIONS += \
    product \
    system \
    system_ext

# Dynamic partitions (lpdump 11/29/2026). Stock groups are main_a / main_b, each
# max 8352956416 bytes; super is 8355053568 bytes. No odm partition.
BOARD_SUPER_PARTITION_SIZE := 8355053568
BOARD_SUPER_PARTITION_GROUPS := main
BOARD_MAIN_SIZE := 8352956416
# Only the partitions the OTA payload carries: delta_generator rejects a group list naming partitions absent from the payload.
BOARD_MAIN_PARTITION_LIST := \
    product \
    system \
    system_ext
BOARD_USES_SYSTEM_DLKMIMAGE := true
BOARD_USES_VENDOR_DLKMIMAGE := true
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm
# The vendor fstab lists erofs and ext4 for system, system_ext and product, so the
# formats can differ per partition. Stock mounts all six as erofs (`mount`, 11/30/2026).
# system, system_ext and product are ext4 with reserved free space so zips flashed from
# recovery can write to them; erofs is read-only whatever its size, and GApps installers
# abort when /system will not mount read-write (LiteGapps, 12/04/2026). vendor and the dlkm
# images stay erofs (copied from slot A).
# General install (docs/install-general.md): Lineage on BOTH slots. Raw sizes per slot:
# system 1423441920 + system_ext 589967360 + product 1039069184 = 3052478464 B. Two slots
# 6104956928 B + two vendor sets 2 x 567750656 = 7240458240 B, against a group max of
# 8352956416 B: spare 1112498176 B. Free space after a flash: system 512 MiB, system_ext
# 128 MiB, product 512 MiB (LiteGapps superlite needs ~271 MB in product). A 1 GiB product
# reserve left only 38723584 B spare. Not natively built or booted yet: the release images
# were made with build_image from this build's intermediates and these reserves.
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_PARTITION_RESERVED_SIZE := 536870912
BOARD_SYSTEM_EXTIMAGE_PARTITION_RESERVED_SIZE := 134217728
BOARD_PRODUCTIMAGE_PARTITION_RESERVED_SIZE := 536870912
# Fixed inode counts. The default (-1) sizes the table to the files present, so the image had 640
# inodes, all used: GApps zips flashed from recovery failed with "No space left on device" with
# 233 MB free (12/06/2026, product_a). 1 inode costs 256 B on disk.
# These are lower bounds only when built via scripts/release/build-images.sh: the stock build_image
# shrinks the count to used+0.2% after its first pass and discards these values. verify-images.sh checks.
BOARD_SYSTEMIMAGE_EXTFS_INODE_COUNT := 16384
BOARD_SYSTEM_EXTIMAGE_EXTFS_INODE_COUNT := 8192
BOARD_PRODUCTIMAGE_EXTFS_INODE_COUNT := 8192
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
# No odm partition. /vendor/odm exists as a directory inside vendor (contains etc).
TARGET_COPY_OUT_ODM := vendor/odm
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext

# Display (getprop ro.sf.lcd_density, 11/30/2026)
TARGET_SCREEN_DENSITY := 280

# VINTF (verbatim from the live phone, 11/30/2026; see docs/vintf.md).
# Vendor is Android 13 (target-level 7, vendor-ndk 33). TODO: stock sepolicy
# 33.0 in manifest.xml may need dropping (sycamore does) since vendor policy is
# rebuilt. Stock-vendor HALs the framework matrices lack are declared (optional)
# in framework_compatibility_matrix.xml.
DEVICE_MANIFEST_FILE := $(DEVICE_PATH)/configs/vintf/manifest.xml
DEVICE_MATRIX_FILE := $(DEVICE_PATH)/configs/vintf/compatibility_matrix.xml
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE := $(DEVICE_PATH)/configs/vintf/framework_compatibility_matrix.xml
# ODM NFC/radio manifests (phone, 11/30/2026) are stored in configs/vintf/odm/
# (manifest_dsds.xml, manifest_ss.xml) and NOT wired: the merged manifest has no
# NFC HAL, and which variant applies per SKU is unknown. TODO: pick via
# DEVICE_MANIFEST_SKUS once the SKU property is captured.

# Lineage Recovery lives in vendor_boot (boot is kernel only, ramdisk_size 0; header v4).
# TODO: TARGET_RECOVERY_FSTAB and UI settings need kansas values (none captured).
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true

# userdata and metadata are f2fs (fstab, 11/30/2026)
TARGET_USERIMAGES_USE_F2FS := true

# /metadata mount point in the system root. Without it first-stage init's SwitchRoot
# cannot move the /metadata mount into the read-only erofs root and aborts
# (pstore 12/04/2026: "Unable to move mount at '/metadata'").
# system/core/rootdir/create_root_structure.mk:72. docs/bringup-log.md, finding 1.
BOARD_USES_METADATA_PARTITION := true

# Wi-Fi: MediaTek gen4m, /dev/wmtWifi present on the phone (11/30/2026).
# Paths and WPA version mirror nevada (same SoC). TODO: nevada's
# WIFI_FEATURE_*_11AX and WIFI_HAL_INTERFACE_COMBINATIONS are unverified on kansas.
WPA_SUPPLICANT_VERSION := VER_0_8_X
WIFI_DRIVER_FW_PATH_PARAM := "/dev/wmtWifi"
WIFI_DRIVER_FW_PATH_STA := "STA"
WIFI_DRIVER_FW_PATH_AP := "AP"
WIFI_DRIVER_FW_PATH_P2P := "P2P"
WIFI_DRIVER_STATE_CTRL_PARAM := "/dev/wmtWifi"
WIFI_DRIVER_STATE_ON := "1"
WIFI_DRIVER_STATE_OFF := "0"

# Boot images (vendor_boot header parsed from the uploaded dump; kernel_addr
# 0x40000000, ramdisk_addr 0x66f00000, tags_addr = dtb_addr 0x47c80000).
# Partition sizes are the dump sizes: boot 64 MiB, vendor_boot 64 MiB, init_boot 8 MiB.
BOARD_BOOT_HEADER_VERSION := 4
BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864
# The header carries only bootopt; the bootloader appends the rest of /proc/cmdline.
BOARD_KERNEL_CMDLINE += bootopt=64S3,32N2,64N2
BOARD_KERNEL_BASE := 0x40000000
BOARD_KERNEL_OFFSET := 0x00000000
BOARD_RAMDISK_OFFSET := 0x26f00000
BOARD_KERNEL_TAGS_OFFSET := 0x07c80000
BOARD_DTB_OFFSET := 0x07c80000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --base $(BOARD_KERNEL_BASE)
BOARD_MKBOOTIMG_ARGS += --kernel_offset $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)
BOARD_MKBOOTIMG_ARGS += --pagesize $(BOARD_KERNEL_PAGESIZE)
BOARD_MKBOOTIMG_INIT_ARGS += --header_version $(BOARD_INIT_BOOT_HEADER_VERSION)

# Recovery: TWRP in vendor_boot_a is the default. The build's vendor_boot.img (Lineage
# Recovery) is the opt-in and overwrites it (README.md).
# The stock vendor_boot ramdisk carries 195 early-boot .ko (docs/stock-layout.md); a
# vendor_boot has them; whether Lineage's needs them is unverified (the TWRP vendor_boot
# carries none, yet the phone appears to boot with it). Kept to match stock. Committed in
# vendor_ramdisk_modules/ with the stock modules.load (174, first-stage order) and
# modules.load.recovery (189). All 195 declare a GPL license; see that directory's README.md.
# Not booted. Built image: the platform ramdisk has the modules but no init, sepolicy or
# prop.default (the stock one does), so it likely fails to mount root.
KANSAS_VR_MODULES := $(DEVICE_PATH)/vendor_ramdisk_modules
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(wildcard $(KANSAS_VR_MODULES)/*.ko)
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(shell cat $(KANSAS_VR_MODULES)/modules.load)
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(shell cat $(KANSAS_VR_MODULES)/modules.load.recovery)

# Kernel
# Stock kernel is 5.15.189-android13-8-00018-... See kernel/README.md.
# Prebuilt stock kernel (Image.gz from boot_a, 21548278 B) and dtb (from vendor_boot_a,
# 183159 B, header v4 keeps the dtb in vendor_boot). Source: stock firmware
# W1VKS36H.9-12-12 boot.img/vendor_boot.img/dtbo.img, unpacked with unpack_bootimg.py.
TARGET_KERNEL_ARCH := arm64
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilts/Image.gz
BOARD_KERNEL_IMAGE_NAME := Image.gz
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilts
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilts/dtbo.img

# Verified boot
# Stock chain (vbmeta_a/_b, vbmeta_system_a/_b dumped 11/30/2026): SHA256_RSA2048,
# 520-byte public key (SHA-1 fd29248b78aa9d6427e8f569eda90be62b9fa0ee) in all four.
# vbmeta_a holds hash descriptors for boot, dtbo, init_boot, vendor_boot and four
# hashtree descriptors, and chains vbmeta_system at rollback index location 2.
# Rollback index: vbmeta_a 22, vbmeta_system_a 22; slot _b holds 9 and 9.
# TODO: decide whether the build emits a vbmeta at all. If it ever does, its rollback
#       index must be at least 22 (BOARD_AVB_ROLLBACK_INDEX and
#       BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX, location 2). Nevada's 20 would be lower.

# Security patch
# ro.vendor.build.security_patch = 2026-09-01 (getprop, 11/30/2026); the boot_a AVB
# footer also records 2026-09-01.
BOOT_SECURITY_PATCH := 2026-09-01
VENDOR_SECURITY_PATCH := 2026-09-01

# No proprietary vendor tree: the stock vendor stays on the phone (README.md).

# Policy for the MediaTek IMS stack (ims/ims.mk). Stock vendor policy is untouched.
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += device/motorola/kansas/sepolicy/system_ext/private

# Stock vendor is Android 13 and its MediaTek props are labeled vendor_default_prop. The IMS packages run in domain
# radio (coredomain) and must read them; Treble forbids that (private/property.te:164, public/property.te:353).
# Disables the Treble sysprop neverallow compile check only; the allow lives in sepolicy/system_ext/private/radio_ims.te.
BUILD_BROKEN_TREBLE_SYSPROP_NEVERALLOW := true
