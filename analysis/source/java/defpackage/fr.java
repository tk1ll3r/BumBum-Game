package defpackage;

/* JADX INFO: loaded from: classes.dex */
final class fr implements ph {
    private /* synthetic */ fl a;

    fr(fl flVar) {
        this.a = flVar;
    }

    @Override // defpackage.ph
    public final void a(pk pkVar, pm pmVar) {
        this.a.d.a(this.a.h, "Purchase finished: " + pkVar + ", purchase: " + pmVar);
        if (this.a.s != null) {
            if (!pkVar.b()) {
                this.a.s.a(pmVar, this.a.k);
                this.a.d.a(this.a.h, "Purchase successful.");
            } else {
                ms.a("INAPP_PURCHASE", "ERROR", pkVar.a);
            }
        }
    }
}