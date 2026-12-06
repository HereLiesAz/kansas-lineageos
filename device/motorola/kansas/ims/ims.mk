# MediaTek IMS stack from stock (VoLTE/IMS PDN; required for data and NR_SA on the Mint/T-Mobile eSIM).
# Without it the network rejects the UE (reject_cause=114) and the phone stays out of service
# (Lineage dump 12/04/2026 vs stock dump 12/05/2026; docs/bringup-log.md).
# Blobs: run scripts/extract-ims.sh on a stock-booted phone first.

PRODUCT_PACKAGES += \
    kansas-ims-stubs \
    mediatek-carrier-config-manager \
    mediatek-common \
    mediatek-framework \
    mediatek-ims-base \
    mediatek-ims-oem-plugin \
    mtk-telephony-common \
    mtk-moto-ims-ext \
    mtk-moto-telephony-ext \
    com.mediatek.ims.rcsua \
    com.mediatek.ims.rcsua.xml \
    com.mediatek.ims.config.xml \
    privapp-permissions-kansas-ims.xml \
    libimsma \
    libimsma_adapt \
    libimsma_rtp \
    libimsma_socketwrapper \
    ImsService \
    libmtk_vt_wrapper \
    ApmService \
    MtkCapCtrl \
    MtkGbaService \
    MtkTelephonyAssist \
    RcsUaService \
    OP12Ims \
    mediatek-res

# Stock BOOTCLASSPATH order: ..., ims-common, mediatek-carrier-config-manager, mediatek-common,
# mediatek-framework, mediatek-ims-base, moto-echolocateapi (stock bootclasspath.pb).
# The remaining jars have no stock classpath entry that was readable; boot placement is the superset.
# mtk-moto-telephony-ext is installed but NOT a boot jar: its IMtkRadioExModem lacks setResponseFunctionsAssist; each app carries its own newer HIDL classes (stock does the same), and a boot copy shadows them (NoSuchMethodError in com.android.phone).
PRODUCT_BOOT_JARS += \
    platform:mediatek-carrier-config-manager \
    platform:mediatek-common \
    platform:mediatek-framework \
    platform:mediatek-ims-base \
    platform:mediatek-ims-oem-plugin \
    platform:mtk-telephony-common \
    platform:mtk-moto-ims-ext \
    platform:kansas-ims-stubs

# Stock ViLTE/ViWiFi need libhidltransport.so, which Android 16 lacks. Keep them off.
PRODUCT_SYSTEM_EXT_PROPERTIES += \
    persist.vendor.mtk.vilte.enable=0 \
    persist.vendor.mtk.viwifi.enable=0