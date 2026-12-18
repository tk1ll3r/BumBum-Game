package defpackage;

import java.io.Closeable;
import java.io.InputStream;

/* JADX INFO: loaded from: classes.dex */
public final class ai implements Closeable {
    final InputStream[] a;

    private ai(ac acVar, String str, long j, InputStream[] inputStreamArr, long[] jArr) {
        this.a = inputStreamArr;
    }

    /* synthetic */ ai(ac acVar, String str, long j, InputStream[] inputStreamArr, long[] jArr, byte b) {
        this(acVar, str, j, inputStreamArr, jArr);
    }

    @Override // java.io.Closeable, java.lang.AutoCloseable
    public final void close() {
        for (InputStream inputStream : this.a) {
            ci.a(inputStream);
        }
    }
}