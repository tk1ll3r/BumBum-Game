package defpackage;

import android.os.Build;
import android.os.Environment;

/* JADX INFO: loaded from: classes.dex */
public final class ov {
    public static int a = 0;
    public static int b = 0;
    public static int c = 1;
    public static final String d = String.valueOf(Build.MANUFACTURER) + " " + Build.MODEL + " " + Build.VERSION.RELEASE;
    private static final String g = String.valueOf(Environment.getExternalStorageDirectory().getAbsolutePath()) + "/";
    public static final String e = String.valueOf(g) + "Scoin/Updates/";
    public static int f = 20;
}