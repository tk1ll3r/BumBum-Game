package defpackage;

import android.text.TextUtils;

/* JADX INFO: loaded from: classes.dex */
final class fp implements pf {
    final /* synthetic */ fl a;

    fp(fl flVar) {
        this.a = flVar;
    }

    @Override // defpackage.pf
    public final void a(pm pmVar, pk pkVar) {
        this.a.d.a(this.a.h, "Consumption finished. Purchase: " + pmVar + ", result: " + pkVar);
        if (this.a.s == null) {
            return;
        }
        if (pkVar.a()) {
            this.a.d.a(this.a.h, "Consumption successful. Provisioning.");
            String str = pmVar.d;
            if (this.a.l != null && this.a.l.size() > 0) {
                for (ne neVar : this.a.l) {
                    String str2 = neVar.b;
                    if (TextUtils.equals(neVar.a, str)) {
                        if (TextUtils.isEmpty(this.a.c.t())) {
                            new fq(this, str2).execute(new Void[0]);
                        } else {
                            this.a.e.h(this.a.c.d(), this.a.c.e(), this.a.c.t(), "fb_mobile_purchase", neVar.b, fl.e(this.a), fl.f(this.a));
                        }
                        this.a.f.show();
                        this.a.e.c(this.a.h, this.a.c.k(), this.a.t, neVar.b, pmVar.b, String.valueOf(pmVar.g) + ",TransID: " + pmVar.b, String.valueOf(pmVar.c) + "|" + pmVar.d + "|" + pmVar.f, fl.a(this.a, String.valueOf(neVar.c), this.a.m.b), fl.i(this.a));
                    }
                }
            }
        } else {
            ms.a("INAPP_COMSUME", "ERROR", pkVar.a);
        }
        this.a.d.a(this.a.h, "End consumption flow.");
    }
}