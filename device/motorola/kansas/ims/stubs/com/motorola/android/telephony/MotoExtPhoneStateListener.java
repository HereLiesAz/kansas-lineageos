package com.motorola.android.telephony;

/**
 * Stand-in for a Motorola class that stock framework code references but no stock partition defines.
 * Stock moto-telephony.jar, services.jar, mtk-telephony-common.jar and mtk-moto-ims-ext.jar only refer to it
 * (dumps checked 12/05/2026), so it is never loaded on stock. This stub makes ImsService's eager linking succeed.
 */
public class MotoExtPhoneStateListener {
    protected Integer mSubId;

    public MotoExtPhoneStateListener(Integer subId) { mSubId = subId; }

    public MotoExtPhoneStateListener(Integer subId, android.os.Looper looper) { mSubId = subId; }
}