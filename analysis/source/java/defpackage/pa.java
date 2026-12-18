package defpackage;

import android.os.Handler;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class pa implements Runnable {
    private /* synthetic */ oy a;
    private final /* synthetic */ boolean b;
    private final /* synthetic */ List c;
    private final /* synthetic */ pj d;
    private final /* synthetic */ Handler e;

    public pa(oy oyVar, boolean z, List list, pj pjVar, Handler handler) {
        this.a = oyVar;
        this.b = z;
        this.c = list;
        this.d = pjVar;
        this.e = handler;
    }

    @Override // java.lang.Runnable
    public final void run() {
        pk pkVar = new pk(0, "Inventory refresh successful.");
        pl plVarA = null;
        try {
            plVarA = this.a.a(this.b, this.c);
        } catch (ox e) {
            pkVar = e.a;
        }
        this.a.b();
        if (!this.a.c && this.d != null) {
            this.e.post(new pb(this, this.d, pkVar, plVarA));
        }
    }
}