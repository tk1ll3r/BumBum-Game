package defpackage;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.OutputStream;

/* JADX INFO: loaded from: classes.dex */
public final class af {
    final ah a;
    final boolean[] b;
    boolean c;
    final /* synthetic */ ac d;

    private af(ac acVar, ah ahVar) {
        this.d = acVar;
        this.a = ahVar;
        this.b = ahVar.c ? null : new boolean[acVar.h];
    }

    /* synthetic */ af(ac acVar, ah ahVar, byte b) {
        this(acVar, ahVar);
    }

    public final OutputStream a(int i) {
        OutputStream agVar;
        FileOutputStream fileOutputStream;
        if (this.d.h <= 0) {
            throw new IllegalArgumentException("Expected index 0 to be greater than 0 and less than the maximum value count of " + this.d.h);
        }
        synchronized (this.d) {
            if (this.a.d != this) {
                throw new IllegalStateException();
            }
            if (!this.a.c) {
                this.b[0] = true;
            }
            File fileB = this.a.b(0);
            try {
                fileOutputStream = new FileOutputStream(fileB);
            } catch (FileNotFoundException e) {
                this.d.b.mkdirs();
                try {
                    fileOutputStream = new FileOutputStream(fileB);
                } catch (FileNotFoundException e2) {
                    agVar = ac.p;
                }
            }
            agVar = new ag(this, fileOutputStream, (byte) 0);
        }
        return agVar;
    }

    public final void a() {
        this.d.a(this, false);
    }
}