/* Stub for stock libmtk_vt_wrapper.so (video-call JNI). The real library pulls a chain of stock native deps; ImsApp aborts
   in System.loadLibrary without it, so mwis never registers and com.android.phone NPEs. Every export returns 0; VT stays disabled
   (config_device_vt_available is not set). Export list = the 87 symbols of the stock library (JNI entry points plus its C++ exports). */
#include <stdint.h>
int32_t JNI_OnLoad(void *vm, void *reserved) { (void)vm; (void)reserved; return 0x00010006; }
intptr_t stub_1() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nFinalization");
intptr_t stub_1() { return 0; }
intptr_t stub_2() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nInitRefVTP");
intptr_t stub_2() { return 0; }
intptr_t stub_3() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nInitialization");
intptr_t stub_3() { return 0; }
intptr_t stub_4() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nRequestPeerConfig");
intptr_t stub_4() { return 0; }
intptr_t stub_5() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nResponseLocalConfig");
intptr_t stub_5() { return 0; }
intptr_t stub_6() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nSetCamera");
intptr_t stub_6() { return 0; }
intptr_t stub_7() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nSetCameraParameters");
intptr_t stub_7() { return 0; }
intptr_t stub_8() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nSetCameraParametersOnly");
intptr_t stub_8() { return 0; }
intptr_t stub_9() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nSetDeviceOrientation");
intptr_t stub_9() { return 0; }
intptr_t stub_10() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nSetDisplaySurface");
intptr_t stub_10() { return 0; }
intptr_t stub_11() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nSetPreviewSurface");
intptr_t stub_11() { return 0; }
intptr_t stub_12() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nSetSignalLevel");
intptr_t stub_12() { return 0; }
intptr_t stub_13() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nSetUIMode");
intptr_t stub_13() { return 0; }
intptr_t stub_14() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nTagSocketWithUid");
intptr_t stub_14() { return 0; }
intptr_t stub_15() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nTriggerGetOperatorId");
intptr_t stub_15() { return 0; }
intptr_t stub_16() __asm__("Java_com_mediatek_ims_internal_ImsVTProvider_nUpdateNetworkTable");
intptr_t stub_16() { return 0; }
intptr_t stub_17() __asm__("_Z11getVTClientv");
intptr_t stub_17() { return 0; }
intptr_t stub_18() __asm__("_Z11native_initP7_JNIEnvi");
intptr_t stub_18() { return 0; }
intptr_t stub_19() __asm__("_Z13native_deinitP7_JNIEnvi");
intptr_t stub_19() { return 0; }
intptr_t stub_20() __asm__("_Z6notifyiiiiiPKcS0_RKN7android2spINS1_22IGraphicBufferProducerEEE");
intptr_t stub_20() { return 0; }
intptr_t stub_21() __asm__("_ZN9VTService10BnVTClient10onTransactEjRKN7android6ParcelEPS2_j");
intptr_t stub_21() { return 0; }
intptr_t stub_22() __asm__("_ZN9VTService10IVTService11asInterfaceERKN7android2spINS1_7IBinderEEE");
intptr_t stub_22() { return 0; }
intptr_t stub_23() __asm__("_ZN9VTService10IVTService14getDefaultImplEv");
intptr_t stub_23() { return 0; }
intptr_t stub_24() __asm__("_ZN9VTService10IVTService14setDefaultImplEN7android2spIS0_EE");
intptr_t stub_24() { return 0; }
intptr_t stub_25() __asm__("_ZN9VTService10IVTServiceC2Ev");
intptr_t stub_25() { return 0; }
intptr_t stub_26() __asm__("_ZN9VTService10IVTServiceD0Ev");
intptr_t stub_26() { return 0; }
intptr_t stub_27() __asm__("_ZN9VTService10IVTServiceD1Ev");
intptr_t stub_27() { return 0; }
intptr_t stub_28() __asm__("_ZN9VTService10IVTServiceD2Ev");
intptr_t stub_28() { return 0; }
intptr_t stub_29() __asm__("_ZN9VTService11BnVTService10onTransactEjRKN7android6ParcelEPS2_j");
intptr_t stub_29() { return 0; }
intptr_t stub_30() __asm__("_ZN9VTService8VTClient10binderDiedERKN7android2wpINS1_7IBinderEEE");
intptr_t stub_30() { return 0; }
intptr_t stub_31() __asm__("_ZN9VTService8VTClient11getVTClientEv");
intptr_t stub_31() { return 0; }
intptr_t stub_32() __asm__("_ZN9VTService8VTClient12finalizationEi");
intptr_t stub_32() { return 0; }
intptr_t stub_33() __asm__("_ZN9VTService8VTClient12getVTServiceEv");
intptr_t stub_33() { return 0; }
intptr_t stub_34() __asm__("_ZN9VTService8VTClient13DeathNotifier10binderDiedERKN7android2wpINS2_7IBinderEEE");
intptr_t stub_34() { return 0; }
intptr_t stub_35() __asm__("_ZN9VTService8VTClient14initializationEiib");
intptr_t stub_35() { return 0; }
intptr_t stub_36() __asm__("_ZN9VTService8VTClient14notifyCallbackEiiiiiRKN7android7String8ES4_RKNS1_2spINS1_22IGraphicBufferProducerEEE");
intptr_t stub_36() { return 0; }
intptr_t stub_37() __asm__("_ZN9VTService8VTClient14setSignalLevelEii");
intptr_t stub_37() { return 0; }
intptr_t stub_38() __asm__("_ZN9VTService8VTClient15releaseVTClientEv");
intptr_t stub_38() { return 0; }
intptr_t stub_39() __asm__("_ZN9VTService8VTClient16tagSocketWithUidEi");
intptr_t stub_39() { return 0; }
intptr_t stub_40() __asm__("_ZN9VTService8VTClient17setDisplaySurfaceEiRKN7android2spINS1_7SurfaceEEE");
intptr_t stub_40() { return 0; }
intptr_t stub_41() __asm__("_ZN9VTService8VTClient17setPreviewSurfaceEiRKN7android2spINS1_7SurfaceEEE");
intptr_t stub_41() { return 0; }
intptr_t stub_42() __asm__("_ZN9VTService8VTClient18updateNetworkTableEbiN7android7String8E");
intptr_t stub_42() { return 0; }
intptr_t stub_43() __asm__("_ZN9VTService8VTClient19setCameraParametersEiiPN7android17sensor_info_vilteE");
intptr_t stub_43() { return 0; }
intptr_t stub_44() __asm__("_ZN9VTService8VTClient20requestSessionModifyEiRKN7android7String8E");
intptr_t stub_44() { return 0; }
intptr_t stub_45() __asm__("_ZN9VTService8VTClient20setDeviceOrientationEii");
intptr_t stub_45() { return 0; }
intptr_t stub_46() __asm__("_ZN9VTService8VTClient20triggerGetOperatorIdEv");
intptr_t stub_46() { return 0; }
intptr_t stub_47() __asm__("_ZN9VTService8VTClient21responseSessionModifyEiRKN7android7String8E");
intptr_t stub_47() { return 0; }
intptr_t stub_48() __asm__("_ZN9VTService8VTClient23setCameraParametersOnlyEiPN7android17sensor_info_vilteE");
intptr_t stub_48() { return 0; }
intptr_t stub_49() __asm__("_ZN9VTService8VTClient9setCameraEii");
intptr_t stub_49() { return 0; }
intptr_t stub_50() __asm__("_ZN9VTService8VTClient9setUIModeEiNS_14VT_SRV_UI_MODEE");
intptr_t stub_50() { return 0; }
intptr_t stub_51() __asm__("_ZN9VTService9IVTClient11asInterfaceERKN7android2spINS1_7IBinderEEE");
intptr_t stub_51() { return 0; }
intptr_t stub_52() __asm__("_ZN9VTService9IVTClient14getDefaultImplEv");
intptr_t stub_52() { return 0; }
intptr_t stub_53() __asm__("_ZN9VTService9IVTClient14setDefaultImplEN7android2spIS0_EE");
intptr_t stub_53() { return 0; }
intptr_t stub_54() __asm__("_ZN9VTService9IVTClientC2Ev");
intptr_t stub_54() { return 0; }
intptr_t stub_55() __asm__("_ZN9VTService9IVTClientD0Ev");
intptr_t stub_55() { return 0; }
intptr_t stub_56() __asm__("_ZN9VTService9IVTClientD1Ev");
intptr_t stub_56() { return 0; }
intptr_t stub_57() __asm__("_ZN9VTService9IVTClientD2Ev");
intptr_t stub_57() { return 0; }
intptr_t stub_58() __asm__("_ZNK9VTService10IVTService22getInterfaceDescriptorEv");
intptr_t stub_58() { return 0; }
intptr_t stub_59() __asm__("_ZNK9VTService9IVTClient22getInterfaceDescriptorEv");
intptr_t stub_59() { return 0; }
intptr_t stub_60() __asm__("_ZThn16_N9VTService10BnVTClient10onTransactEjRKN7android6ParcelEPS2_j");
intptr_t stub_60() { return 0; }
intptr_t stub_61() __asm__("_ZThn16_N9VTService11BnVTService10onTransactEjRKN7android6ParcelEPS2_j");
intptr_t stub_61() { return 0; }
intptr_t stub_62() __asm__("_ZThn40_N9VTService8VTClient10binderDiedERKN7android2wpINS1_7IBinderEEE");
intptr_t stub_62() { return 0; }
intptr_t stub_63() __asm__("_ZThn48_N9VTService8VTClient12finalizationEi");
intptr_t stub_63() { return 0; }
intptr_t stub_64() __asm__("_ZThn48_N9VTService8VTClient14initializationEiib");
intptr_t stub_64() { return 0; }
intptr_t stub_65() __asm__("_ZThn48_N9VTService8VTClient14setSignalLevelEii");
intptr_t stub_65() { return 0; }
intptr_t stub_66() __asm__("_ZThn48_N9VTService8VTClient16tagSocketWithUidEi");
intptr_t stub_66() { return 0; }
intptr_t stub_67() __asm__("_ZThn48_N9VTService8VTClient17setDisplaySurfaceEiRKN7android2spINS1_7SurfaceEEE");
intptr_t stub_67() { return 0; }
intptr_t stub_68() __asm__("_ZThn48_N9VTService8VTClient17setPreviewSurfaceEiRKN7android2spINS1_7SurfaceEEE");
intptr_t stub_68() { return 0; }
intptr_t stub_69() __asm__("_ZThn48_N9VTService8VTClient18updateNetworkTableEbiN7android7String8E");
intptr_t stub_69() { return 0; }
intptr_t stub_70() __asm__("_ZThn48_N9VTService8VTClient19setCameraParametersEiiPN7android17sensor_info_vilteE");
intptr_t stub_70() { return 0; }
intptr_t stub_71() __asm__("_ZThn48_N9VTService8VTClient20requestSessionModifyEiRKN7android7String8E");
intptr_t stub_71() { return 0; }
intptr_t stub_72() __asm__("_ZThn48_N9VTService8VTClient20setDeviceOrientationEii");
intptr_t stub_72() { return 0; }
intptr_t stub_73() __asm__("_ZThn48_N9VTService8VTClient20triggerGetOperatorIdEv");
intptr_t stub_73() { return 0; }
intptr_t stub_74() __asm__("_ZThn48_N9VTService8VTClient21responseSessionModifyEiRKN7android7String8E");
intptr_t stub_74() { return 0; }
intptr_t stub_75() __asm__("_ZThn48_N9VTService8VTClient23setCameraParametersOnlyEiPN7android17sensor_info_vilteE");
intptr_t stub_75() { return 0; }
intptr_t stub_76() __asm__("_ZThn48_N9VTService8VTClient9setCameraEii");
intptr_t stub_76() { return 0; }
intptr_t stub_77() __asm__("_ZThn48_N9VTService8VTClient9setUIModeEiNS_14VT_SRV_UI_MODEE");
intptr_t stub_77() { return 0; }
intptr_t stub_78() __asm__("_ZThn8_N9VTService10IVTServiceD0Ev");
intptr_t stub_78() { return 0; }
intptr_t stub_79() __asm__("_ZThn8_N9VTService10IVTServiceD1Ev");
intptr_t stub_79() { return 0; }
intptr_t stub_80() __asm__("_ZThn8_N9VTService8VTClient14notifyCallbackEiiiiiRKN7android7String8ES4_RKNS1_2spINS1_22IGraphicBufferProducerEEE");
intptr_t stub_80() { return 0; }
intptr_t stub_81() __asm__("_ZThn8_N9VTService9IVTClientD0Ev");
intptr_t stub_81() { return 0; }
intptr_t stub_82() __asm__("_ZThn8_N9VTService9IVTClientD1Ev");
intptr_t stub_82() { return 0; }
intptr_t stub_83() __asm__("_ZTv0_n24_N9VTService10IVTServiceD0Ev");
intptr_t stub_83() { return 0; }
intptr_t stub_84() __asm__("_ZTv0_n24_N9VTService10IVTServiceD1Ev");
intptr_t stub_84() { return 0; }
intptr_t stub_85() __asm__("_ZTv0_n24_N9VTService9IVTClientD0Ev");
intptr_t stub_85() { return 0; }
intptr_t stub_86() __asm__("_ZTv0_n24_N9VTService9IVTClientD1Ev");
intptr_t stub_86() { return 0; }
