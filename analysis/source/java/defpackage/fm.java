package defpackage;

import android.app.Activity;
import android.util.Log;

/* JADX INFO: loaded from: classes.dex */
final class fm implements pj {
    private /* synthetic */ fl a;

    fm(fl flVar) {
        this.a = flVar;
    }

    @Override // defpackage.pj
    public final void a(pk pkVar, pl plVar) {
        this.a.d.a(this.a.h, "Query inventory finished.");
        if (this.a.s != null) {
            if (pkVar.b()) {
                ms.a("INAPP_QUERY_INVENTORU", "ERROR", pkVar.a);
                return;
            }
            try {
                ms.a("INAPP_QUERY_INVENTORY", "SUCCESS", "");
                for (ne neVar : this.a.l) {
                    pm pmVar = (pm) plVar.b.get(neVar.a);
                    if (pmVar != null) {
                        Log.e("Status", new StringBuilder().append(pmVar.e).toString());
                    }
                    if (pmVar != null) {
                        this.a.d.a(this.a.h, "We have item. Consuming it." + neVar.a);
                        this.a.s.a(pmVar, this.a.k);
                        return;
                    }
                    pn pnVar = (pn) plVar.a.get(neVar.a);
                    oa oaVar = new oa();
                    oaVar.c = String.valueOf(neVar.c);
                    oaVar.a = pnVar.b;
                    oaVar.d = "gp";
                    oaVar.e = neVar.b;
                    String str = neVar.a;
                    this.a.p.add(oaVar);
                }
                this.a.o.notifyDataSetChanged();
                if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
                    this.a.f.dismiss();
                }
                this.a.d.a(this.a.h, "Initial inventory query finished; enabling main UI.");
            } catch (Exception e) {
                if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
                    this.a.f.dismiss();
                }
            }
        }
    }
}