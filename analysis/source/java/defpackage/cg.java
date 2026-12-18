package defpackage;

import java.io.Closeable;
import java.io.EOFException;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.Charset;

/* JADX INFO: loaded from: classes.dex */
final class cg implements Closeable {
    final Charset a;
    int b;
    private final InputStream c;
    private byte[] d;
    private int e;

    public cg(InputStream inputStream, Charset charset) {
        this(inputStream, 8192, charset);
    }

    private cg(InputStream inputStream, int i, Charset charset) {
        if (inputStream == null || charset == null) {
            throw new NullPointerException();
        }
        if (!charset.equals(ci.a)) {
            throw new IllegalArgumentException("Unsupported encoding");
        }
        this.c = inputStream;
        this.a = charset;
        this.d = new byte[8192];
    }

    @Override // java.io.Closeable, java.lang.AutoCloseable
    public final void close() {
        synchronized (this.c) {
            if (this.d != null) {
                this.d = null;
                this.c.close();
            }
        }
    }

    public final String a() {
        int i;
        String string;
        synchronized (this.c) {
            if (this.d == null) {
                throw new IOException("LineReader is closed");
            }
            if (this.e >= this.b) {
                b();
            }
            int i2 = this.e;
            while (i2 != this.b) {
                if (this.d[i2] != 10) {
                    i2++;
                } else {
                    string = new String(this.d, this.e, ((i2 == this.e || this.d[i2 + (-1)] != 13) ? i2 : i2 - 1) - this.e, this.a.name());
                    this.e = i2 + 1;
                    return string;
                }
            }
            ch chVar = new ch(this, (this.b - this.e) + 80);
            loop1: while (true) {
                chVar.write(this.d, this.e, this.b - this.e);
                this.b = -1;
                b();
                i = this.e;
                while (i != this.b) {
                    if (this.d[i] == 10) {
                        break loop1;
                    }
                    i++;
                }
            }
            if (i != this.e) {
                chVar.write(this.d, this.e, i - this.e);
            }
            this.e = i + 1;
            string = chVar.toString();
            return string;
        }
    }

    private void b() throws IOException {
        int i = this.c.read(this.d, 0, this.d.length);
        if (i == -1) {
            throw new EOFException();
        }
        this.e = 0;
        this.b = i;
    }
}