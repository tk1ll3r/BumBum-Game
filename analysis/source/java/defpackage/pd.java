package defpackage;

import java.util.List;

/* JADX INFO: loaded from: classes.dex */
final class pd implements Runnable {
    private final /* synthetic */ pf a;
    private final /* synthetic */ List b;
    private final /* synthetic */ List c;

    pd(pc pcVar, pf pfVar, List list, List list2) {
        this.a = pfVar;
        this.b = list;
        this.c = list2;
    }

    @Override // java.lang.Runnable
    public final void run() {
        this.a.a((pm) this.b.get(0), (pk) this.c.get(0));
    }
}