WITH_GMS := true
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
# kansas is 64-bit only (ro.product.cpu.abilist32 is empty). The evoxdl kansas tree
# (lineage_kansas.mk) inherits core_64_bit_only.mk.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from kansas device
$(call inherit-product, device/motorola/kansas/device.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_NAME := evolution_kansas
PRODUCT_DEVICE := kansas
PRODUCT_MANUFACTURER := motorola
PRODUCT_BRAND := motorola
PRODUCT_MODEL := moto g - 2025

# BuildDesc is `getprop ro.build.description` from the phone (11/30/2026), verbatim,
# including the trailing MW-209.
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="kansas_g_sys-user 16 W1VK36H.9-12-12-2 9e129-4c9769 release-keys MW-209" \
    BuildFingerprint=motorola/kansas_g_sys/kansas:16/W1VK36H.9-12-12-2/9e129-4c9769:user/release-keys
