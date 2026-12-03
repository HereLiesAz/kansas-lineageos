# VINTF inventory

Source: live phone, captured 11/30/2026. Merged files: `device/motorola/kansas/configs/vintf/{manifest,compatibility_matrix}.xml`.
Fragments below are `/vendor/etc/vintf/manifest/*.xml`; count recomputed from the uploads: 49 HALs in 43 files.

| HAL | fmt | version | interface | fragment |
|---|---|---|---|---|
| android.hardware.biometrics.face | aidl | 2 | IFace/default | face-default_2.xml |
| android.hardware.biometrics.face | aidl | 2 | IFace/default | face-default_2.xml |
| android.hardware.biometrics.fingerprint | hidl | 2.1 | IBiometricsFingerprint/default | manifest_IMoto_Fingerprint.xml |
| android.hardware.boot | hidl | - | @1.2::IBootControl/default | android.hardware.boot1.2.xml |
| android.hardware.camera.provider | hidl | 2.6 | ICameraProvider/internal/0 | manifest_cameraproviderhidl.xml |
| android.hardware.camera.provider | hidl | 2.6 | ICameraProvider/internal/0 | manifest_cameraproviderhidl.xml |
| android.hardware.cas | hidl | 1.2 | IMediaCasService/default | android.hardware.cas1.2-service-lazy.xml |
| android.hardware.drm | aidl | 1 | IDrmFactory/clearkey | android.hardware.drm-service.clearkey.xml |
| android.hardware.drm | aidl | 1 | IDrmFactory/widevine | manifest_android.hardware.drm-service.widevine.xml |
| android.hardware.gnss | hidl | 2.1,1.1 | IGnss/default | gnss2.1-service-mediatek.xml |
| android.hardware.gnss | aidl | 2 | IGnss/default | gnss-default.xml |
| android.hardware.graphics.composer3 | aidl | 1 | IComposer/default | manifest_hwcomposer.xml |
| android.hardware.health | aidl | 1 | IHealth/default | android.hardware.health-service.example.xml |
| android.hardware.light | aidl | 2 | ILights/default | lights-mtk-default.xml |
| android.hardware.media.c2 | hidl | 1.1 | @1.0::IComponentStore/default9 | manifest_media_c2_V1_1_atom_only.xml |
| android.hardware.memtrack | aidl | - | IMemtrack/default | memtrack-mediatek.xml |
| android.hardware.neuralnetworks | aidl | 4 | IDevice/mtk-neuron_shim | android.hardware.neuralnetworks-shim-service-mtk.xml |
| android.hardware.power | aidl | 3 | IPower/default | power-mediatek.xml |
| android.hardware.security.keymint | aidl | 2 | IKeyMintDevice/default | android.hardware.security.keymint-service.trustonic.xml |
| android.hardware.security.keymint | aidl | 2 | IRemotelyProvisionedComponent/default | android.hardware.security.keymint-service.trustonic.xml |
| android.hardware.security.secureclock | aidl | - | ISecureClock/default | android.hardware.security.secureclock-service.trustonic.xml |
| android.hardware.security.sharedsecret | aidl | - | ISharedSecret/default | android.hardware.security.sharedsecret-service.trustonic.xml |
| android.hardware.sensors | aidl | 1 | ISensors/default | android.hardware.sensors-multihal.xml |
| android.hardware.usb | aidl | 1 | IUsb/default | android.hardware.usb-aidl-service.mediatek.xml |
| android.hardware.usb.gadget | hidl | 1.1 | IUsbGadget/default | android.hardware.usb.gadget-service.mediatek.xml |
| android.hardware.vibrator | aidl | 2 | IVibrator/default | vibrator-mtk-default.xml |
| android.hardware.vibrator | aidl | 2 | IVibratorManager/default | vibrator-mtk-default.xml |
| android.hardware.wifi | hidl | 1.6 | IWifi/default | android.hardware.wifi1.0-service.xml |
| android.hardware.wifi.hostapd | aidl | - | IHostapd/default | android.hardware.wifi.hostapd.xml |
| android.hardware.wifi.supplicant | aidl | - | ISupplicant/default | android.hardware.wifi.supplicant.xml |
| com.motorola.hardware.biometric.fingerprint | hidl | 1.0 | IMotoFingerPrint/default; IMotoFingerPrintSensorTest/default | manifest_IMoto_Fingerprint.xml |
| com.motorola.hardware.display.panel | aidl | - | IDisplayPanel/default | com.motorola.hardware.display.panel-service.xml |
| com.motorola.hardware.display.touch | aidl | 3 | IMotTouch/default | com.motorola.hardware.display.touch.xml |
| motorola.hardware.camera.imgtuner.aidl | aidl | - | IImageTuning/default | motorola.hardware.camera.imgtuner.aidl.xml |
| motorola.hardware.fdrcontrol | hidl | 1.2 | IFdrControl/default | fdrcontrol_1.2_manifest.xml |
| motorola.hardware.fm | aidl | - | IMotFMRadio/default | motorola.hardware.fm.service.xml |
| motorola.hardware.health | aidl | - | IMotoHealth/default | motorola.hardware.health.service.xml |
| motorola.hardware.input | hidl | 1.1 | IMotInput/default | motorola.hardware.input1.1-service.xml |
| motorola.hardware.mtk.fm | aidl | - | IFM/default | motorola.hardware.mtk.fm.service.xml |
| motorola.hardware.sarwifi | aidl | - | IMtkWifi/default | sarwifi-default.xml |
| motorola.hardware.sensors | aidl | 2 | ISensorsCalibrate/default | motorola.hardware.sensors.xml |
| vendor.dolby.dms | aidl | 1 | IDms/default | dms-service.xml |
| vendor.dolby.dms | aidl | 1 | IDms/default | dms-service.xml |
| vendor.mediatek.hardware.bluetooth.audio | aidl | - | IBluetoothAudioProviderFactory/default | bluetooth_audio.xml |
| vendor.mediatek.hardware.clientapi | hidl | 1.0 | IClientapi/clientapi_hal_service | manifest_clientapi.xml |
| vendor.mediatek.hardware.gnss.batching | aidl | 1 | IMtkGnssBatching/default | mtkgnss-batching.xml |
| vendor.mediatek.hardware.lbs | hidl | 1.0 | ILbs/mtk_lppe_socket_agps | lbs_hidl_service1.0.xml |
| vendor.mediatek.hardware.mtkpower_applist | aidl | 1 | IMtkpower_applist/default | mtkpower_applist-mtk-default.xml |
| vendor.mediatek.hardware.rcs | hidl | 2.0 | IRcs/rcs_hal_service | manifest_rcs.xml |

## Android 13 vendor under Lineage 23.2

Precedent: sycamore (`BoardConfig.mk:30,190-194`, `device.mk:31,230`).

- `BOARD_SHIPPING_API_LEVEL`, `PRODUCT_SHIPPING_API_LEVEL` must be set (else hwservicemanager is dropped, boot hangs). Unapplied: kansas `device.mk` has 35.
- `PRODUCT_EXTRA_VNDK_VERSIONS := 33`. Applied in `device.mk`. Without it the OTA VINTF check failed (12/03/2026): "Vndk version 33 is not supported. Supported versions in framework manifest are: []".
- Stock `<sepolicy><version>33.0</version></sepolicy>` removed from `configs/vintf/manifest.xml`. Without removal `assemble_vintf` failed (12/03/2026): "Cannot override existing value 33.0 with BOARD_SEPOLICY_VERS (which is 202504)".
- Stock-vendor HALs absent from the framework matrices (49 instances: radio ims/se slots, MediaTek, Trustonic) are declared optional in `configs/vintf/framework_compatibility_matrix.xml`, wired by `DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE` in `BoardConfig.mk`. Without it `check_target_files_vintf.py` reported INCOMPATIBLE (12/03/2026); with it the check reports COMPATIBLE. The file was generated from that check's output; it was not checked against the stock vendor manifest on the phone.
- Merged manifest declares HIDL boot 1.0; fragment declares `@1.2::IBootControl/default`. Unreconciled.
