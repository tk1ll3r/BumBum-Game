package defpackage;

/* JADX INFO: loaded from: classes.dex */
final class pb implements Runnable {
    private final /* synthetic */ pj a;
    private final /* synthetic */ pk b;
    private final /* synthetic */ pl c;

    pb(pa paVar, pj pjVar, pk pkVar, pl plVar) {
        this.a = pjVar;
        this.b = pkVar;
        this.c = plVar;
    }

    @Override // java.lang.Runnable
    public final void run() {
        this.a.a(this.b, this.c);
    }
}