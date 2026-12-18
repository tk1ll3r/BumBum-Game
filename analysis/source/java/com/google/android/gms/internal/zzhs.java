package com.google.android.gms.internal;

import android.content.Context;
import java.util.regex.Pattern;
import khandroid.ext.apache.http.impl.client.cache.CacheConfig;

/* JADX INFO: loaded from: classes.dex */
public final class zzhs {
    private static Pattern zzVB = null;

    public static boolean zzV(Context context) {
        return context.getPackageManager().hasSystemFeature("android.hardware.type.watch");
    }

    public static int zzbh(int i) {
        return i / CacheConfig.DEFAULT_MAX_CACHE_ENTRIES;
    }

    public static int zzbi(int i) {
        return (i % CacheConfig.DEFAULT_MAX_CACHE_ENTRIES) / 100;
    }

    public static boolean zzbj(int i) {
        return zzbi(i) == 3;
    }
}