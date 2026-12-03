#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/motorola/kansas

# Dynamic partitions (ro.boot.dynamic_partitions = true)
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Virtual A/B (lpdump header flags: virtual_ab_device). Same inherit as
# evoxdl/android_device_motorola_kansas device.mk:13.
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

# ro.product.first_api_level = 35
PRODUCT_SHIPPING_API_LEVEL := 35

# Stock vendor is vendor-ndk 33 (BoardConfig.mk:78; device compatibility matrix).
# Lineage's framework manifest lists no vendor-ndk version unless it is requested,
# so the OTA's VINTF check fails with "Vndk version 33 is not supported".
PRODUCT_EXTRA_VNDK_VERSIONS := 33

# TODO: boot animation size, PRODUCT_AAPT_* (display is 1604x720 per public specs)
# TODO: overlays, HALs, init scripts, props, fstab, sensors, audio, camera, IMS

# No proprietary vendor tree. Lineage's system, system_ext and product run on the
# stock vendor already on the phone (README.md, Install model).
