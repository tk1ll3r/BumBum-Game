package com.facebook.appevents;

/* JADX INFO: loaded from: classes.dex */
public enum FlushResult {
    SUCCESS,
    SERVER_ERROR,
    NO_CONNECTIVITY,
    UNKNOWN_ERROR;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static FlushResult[] valuesCustom() {
        FlushResult[] flushResultArrValuesCustom = values();
        int length = flushResultArrValuesCustom.length;
        FlushResult[] flushResultArr = new FlushResult[length];
        System.arraycopy(flushResultArrValuesCustom, 0, flushResultArr, 0, length);
        return flushResultArr;
    }
}