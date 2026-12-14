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

# Stock vendor is Android 13 and HIDL-only. With shipping API level > 34 the build
# omits hwservicemanager and the HIDL allocator/memory services, so every vendor HAL
# blocks on hwservicemanager.ready (pstore 12/04/2026; docs/bringup-log.md, finding 3).
# Declares android.hidl.manager in the framework manifest.
# build/make/core/product.mk:325-330, build/make/core/soong_config.mk:684-689.
PRODUCT_HIDL_ENABLED := true
PRODUCT_PACKAGES += \
    hwservicemanager \
    android.hidl.allocator@1.0-service \
    android.hidl.memory@1.0-impl \
    KansasFrameworksOverlay \
    KansasPhoneOverlay \
    KansasSystemUIOverlay \
    OpenEUICC \
    privapp_whitelist_im.angry.openeuicc.xml \
    android.hardware.telephony.euicc.xml

# Stock vendor is vendor-ndk 33 (BoardConfig.mk:78; device compatibility matrix).
# Lineage's framework manifest lists no vendor-ndk version unless it is requested,
# so the OTA's VINTF check fails with "Vndk version 33 is not supported".
PRODUCT_EXTRA_VNDK_VERSIONS := 33

# TODO: boot animation size, PRODUCT_AAPT_* (display is 1604x720 per public specs)
# TODO: overlays, HALs, init scripts, props, fstab, sensors, audio, camera, IMS

# No proprietary vendor tree. Lineage's system, system_ext and product run on the
# stock vendor already on the phone (README.md, Install model).

# Telephony props the stock product build.prop sets and Lineage lacks (stock dump 12/04/2026).
# default_network 26,26 enables NR (5G) in both slots; esim_slot_id 1 marks the eSIM slot.
PRODUCT_PRODUCT_PROPERTIES += \
    ro.telephony.default_network=26,26 \
    ro.telephony.esim_slot_id=1

# Bluetooth profile enables. Android 16's AdapterServiceConfig reads one
# bluetooth.profile.* property per profile and treats a missing one as disabled.
# Stock product build.prop sets them; Lineage's product partition does not. Without
# them every classic profile (A2DP, HFP, AVRCP, HID, PAN, ...) is off: devices pair
# and connect at the ACL level, then drop because no profile accepts the link
# (phone log 12/13/2026: "AdapterServiceConfig: init: profile= A2DP, enabled=false").
# List follows other Lineage device trees' vendor.prop. A2DP offload props are left
# out: the MT6631 reports A2dpOffloadEnabled false and the Qualcomm props do not apply.
PRODUCT_PRODUCT_PROPERTIES += \
    bluetooth.profile.a2dp.source.enabled=true \
    bluetooth.profile.asha.central.enabled=true \
    bluetooth.profile.avrcp.target.enabled=true \
    bluetooth.profile.bas.client.enabled=true \
    bluetooth.profile.gatt.enabled=true \
    bluetooth.profile.hfp.ag.enabled=true \
    bluetooth.profile.hid.device.enabled=true \
    bluetooth.profile.hid.host.enabled=true \
    bluetooth.profile.map.server.enabled=true \
    bluetooth.profile.opp.enabled=true \
    bluetooth.profile.pan.nap.enabled=true \
    bluetooth.profile.pan.panu.enabled=true \
    bluetooth.profile.pbap.server.enabled=true \
    bluetooth.profile.sap.server.enabled=true

# Start the stock NFC HAL, which the vendor script never does on this system.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/init/kansas-nfc.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/kansas-nfc.rc

# Stock vendor Bluetooth audio HAL is silent with this stack. Mount a fixed one over
# it at boot (bluetooth-audio/README.md). Rebuild the library with link-single.py.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/bluetooth/audio.bluetooth.default.so:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/kansas-bt/audio.bluetooth.default.so \
    $(LOCAL_PATH)/init/kansas-bt-audio.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/kansas-bt-audio.rc

# Stock MediaTek IMS stack (VoLTE/IMS PDN, needed for data on the eSIM).
$(call inherit-product, device/motorola/kansas/ims/ims.mk)
