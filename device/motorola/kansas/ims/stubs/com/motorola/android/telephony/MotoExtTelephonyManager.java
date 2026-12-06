package com.motorola.android.telephony;

/** No-op stand-in; see MotoExtPhoneStateListener. */
public class MotoExtTelephonyManager {
    public MotoExtTelephonyManager(android.content.Context context) {}

    public MotoExtTelephonyManager(android.content.Context context, int slot) {}

    public boolean getAndResetInTestEmergencyCall(int slot) { return false; }

    public int getVoiceDomainSetting() { return 0; }

    public boolean setVoiceDomainSetting(int value) { return false; }

    public void listen(MotoExtPhoneStateListener listener, int events) {}
}