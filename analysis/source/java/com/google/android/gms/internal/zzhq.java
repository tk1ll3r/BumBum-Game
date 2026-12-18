package com.google.android.gms.internal;

import com.wsg.dnd.sdk.AbstractSdk;

/* JADX INFO: loaded from: classes.dex */
public final class zzhq {
    public static void zza(StringBuilder sb, double[] dArr) {
        int length = dArr.length;
        for (int i = 0; i < length; i++) {
            if (i != 0) {
                sb.append(AbstractSdk.SPLIT_CHAR2);
            }
            sb.append(Double.toString(dArr[i]));
        }
    }

    public static void zza(StringBuilder sb, float[] fArr) {
        int length = fArr.length;
        for (int i = 0; i < length; i++) {
            if (i != 0) {
                sb.append(AbstractSdk.SPLIT_CHAR2);
            }
            sb.append(Float.toString(fArr[i]));
        }
    }

    public static void zza(StringBuilder sb, int[] iArr) {
        int length = iArr.length;
        for (int i = 0; i < length; i++) {
            if (i != 0) {
                sb.append(AbstractSdk.SPLIT_CHAR2);
            }
            sb.append(Integer.toString(iArr[i]));
        }
    }

    public static void zza(StringBuilder sb, long[] jArr) {
        int length = jArr.length;
        for (int i = 0; i < length; i++) {
            if (i != 0) {
                sb.append(AbstractSdk.SPLIT_CHAR2);
            }
            sb.append(Long.toString(jArr[i]));
        }
    }

    public static <T> void zza(StringBuilder sb, T[] tArr) {
        int length = tArr.length;
        for (int i = 0; i < length; i++) {
            if (i != 0) {
                sb.append(AbstractSdk.SPLIT_CHAR2);
            }
            sb.append(tArr[i].toString());
        }
    }

    public static void zza(StringBuilder sb, String[] strArr) {
        int length = strArr.length;
        for (int i = 0; i < length; i++) {
            if (i != 0) {
                sb.append(AbstractSdk.SPLIT_CHAR2);
            }
            sb.append("\"").append(strArr[i]).append("\"");
        }
    }

    public static void zza(StringBuilder sb, boolean[] zArr) {
        int length = zArr.length;
        for (int i = 0; i < length; i++) {
            if (i != 0) {
                sb.append(AbstractSdk.SPLIT_CHAR2);
            }
            sb.append(Boolean.toString(zArr[i]));
        }
    }
}