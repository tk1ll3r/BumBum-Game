package com.facebook.appevents;

/* JADX INFO: loaded from: classes.dex */
enum FlushReason {
    EXPLICIT,
    TIMER,
    SESSION_CHANGE,
    PERSISTED_EVENTS,
    EVENT_THRESHOLD,
    EAGER_FLUSHING_EVENT;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static FlushReason[] valuesCustom() {
        FlushReason[] flushReasonArrValuesCustom = values();
        int length = flushReasonArrValuesCustom.length;
        FlushReason[] flushReasonArr = new FlushReason[length];
        System.arraycopy(flushReasonArrValuesCustom, 0, flushReasonArr, 0, length);
        return flushReasonArr;
    }
}