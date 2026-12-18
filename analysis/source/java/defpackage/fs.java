package defpackage;

import android.os.Handler;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes.dex */
final class fs implements pi {
    private /* synthetic */ fl a;

    fs(fl flVar) {
        this.a = flVar;
    }

    @Override // defpackage.pi
    public final void a(pk pkVar) {
        this.a.d.a(this.a.h, "Setup finished.");
        if (pkVar.a()) {
            if (this.a.s != null) {
                this.a.d.a(this.a.h, "Setup successful. Querying inventory.");
                oy oyVar = this.a.s;
                ArrayList arrayList = this.a.i;
                pj pjVar = this.a.j;
                Handler handler = new Handler();
                oyVar.a();
                oyVar.a("queryInventory");
                oyVar.b("refresh inventory");
                new Thread(new pa(oyVar, true, arrayList, pjVar, handler)).start();
                return;
            }
            return;
        }
        ms.a("INAPP_SETUP", "ERROR", pkVar.a);
    }
}