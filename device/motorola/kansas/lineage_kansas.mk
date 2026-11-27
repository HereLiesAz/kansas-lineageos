#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
# TODO: kansas is 64-bit only (ro.product.cpu.abilist32 is empty). Confirm core_64_bit.mk
# is the right base or whether a 64-bit-only variant is needed.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from kansas device
$(call inherit-product, device/motorola/kansas/device.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_NAME := lineage_kansas
PRODUCT_DEVICE := kansas
PRODUCT_MANUFACTURER := motorola
PRODUCT_BRAND := motorola
PRODUCT_MODEL := moto g - 2025

# TODO: BuildDesc / BuildFingerprint / DeviceProduct from `getprop ro.build.fingerprint`
