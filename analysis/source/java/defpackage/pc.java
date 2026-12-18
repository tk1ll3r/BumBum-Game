package defpackage;

import android.os.Handler;
import android.os.RemoteException;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
final class pc implements Runnable {
    private /* synthetic */ oy a;
    private final /* synthetic */ List b;
    private final /* synthetic */ pf c;
    private final /* synthetic */ Handler d;
    private final /* synthetic */ pg e;

    pc(oy oyVar, List list, pf pfVar, Handler handler, pg pgVar) {
        this.a = oyVar;
        this.b = list;
        this.c = pfVar;
        this.d = handler;
        this.e = pgVar;
    }

    @Override // java.lang.Runnable
    public final void run() {
        ArrayList arrayList = new ArrayList();
        for (pm pmVar : this.b) {
            try {
                oy oyVar = this.a;
                oyVar.a();
                oyVar.a("consume");
                if (!pmVar.a.equals("inapp")) {
                    throw new ox(-1010, "Items of type '" + pmVar.a + "' can't be consumed.");
                }
                try {
                    String str = pmVar.f;
                    String str2 = pmVar.d;
                    if (str == null || str.equals("")) {
                        oyVar.d("Can't consume " + str2 + ". No token.");
                        throw new ox(-1007, "PurchaseInfo is missing token for sku: " + str2 + " " + pmVar);
                    }
                    oyVar.c("Consuming sku: " + str2 + ", token: " + str);
                    int iConsumePurchase = oyVar.g.consumePurchase(3, oyVar.f.getPackageName(), str);
                    if (iConsumePurchase == 0) {
                        oyVar.c("Successfully consumed sku: " + str2);
                        arrayList.add(new pk(0, "Successful consume of sku " + pmVar.d));
                    } else {
                        oyVar.c("Error consuming consuming sku " + str2 + ". " + oy.a(iConsumePurchase));
                        throw new ox(iConsumePurchase, "Error consuming sku " + str2);
                    }
                } catch (RemoteException e) {
                    throw new ox(-1001, "Remote exception while consuming. PurchaseInfo: " + pmVar, e);
                }
            } catch (ox e2) {
                arrayList.add(e2.a);
            }
        }
        this.a.b();
        if (!this.a.c && this.c != null) {
            this.d.post(new pd(this, this.c, this.b, arrayList));
        }
        if (!this.a.c && this.e != null) {
            this.d.post(new pe(this, this.e, this.b, arrayList));
        }
    }
}