package defpackage;

import java.io.File;
import java.io.IOException;
import java.util.Arrays;

/* JADX INFO: loaded from: classes.dex */
final class ah {
    final String a;
    final long[] b;
    boolean c;
    af d;
    long e;
    private /* synthetic */ ac f;

    private ah(ac acVar, String str) {
        this.f = acVar;
        this.a = str;
        this.b = new long[acVar.h];
    }

    /* synthetic */ ah(ac acVar, String str, byte b) {
        this(acVar, str);
    }

    public final String a() {
        StringBuilder sb = new StringBuilder();
        for (long j : this.b) {
            sb.append(' ').append(j);
        }
        return sb.toString();
    }

    void a(String[] strArr) throws IOException {
        if (strArr.length != this.f.h) {
            throw b(strArr);
        }
        for (int i = 0; i < strArr.length; i++) {
            try {
                this.b[i] = Long.parseLong(strArr[i]);
            } catch (NumberFormatException e) {
                throw b(strArr);
            }
        }
    }

    private static IOException b(String[] strArr) throws IOException {
        throw new IOException("unexpected journal line: " + Arrays.toString(strArr));
    }

    public final File a(int i) {
        return new File(this.f.b, String.valueOf(this.a) + "." + i);
    }

    public final File b(int i) {
        return new File(this.f.b, String.valueOf(this.a) + "." + i + ".tmp");
    }
}