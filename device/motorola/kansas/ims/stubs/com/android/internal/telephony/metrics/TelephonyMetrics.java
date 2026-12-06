package com.android.internal.telephony.metrics;

/** No-op stand-in for the TelephonyMetrics class that stock telephony-common has and Lineage's lacks. */
public class TelephonyMetrics {
    private static final TelephonyMetrics INSTANCE = new TelephonyMetrics();

    public static TelephonyMetrics getInstance() { return INSTANCE; }

    public void writeOnRilSolicitedResponse(int a, int b, int c, int d, Object o) {}

    public void writeOnRilTimeoutResponse(int a, int b, int c) {}

    public void writeRilAnswer(int a, int b) {}

    public void writeRilSendSms(int a, int b, int c, int d, long e) {}
}