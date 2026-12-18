package com.wsg.dnd.sdkutils;

/* JADX INFO: loaded from: classes.dex */
public class SdkUtil {
    public static String[] format(String params, String splitChar) {
        String[] values = params.split(splitChar);
        return values;
    }

    public static boolean check(String[] values, int length) {
        return values != null && values.length >= length;
    }
}