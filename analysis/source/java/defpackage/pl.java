package defpackage;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public final class pl {
    public Map a = new HashMap();
    public Map b = new HashMap();

    pl() {
    }

    final List a(String str) {
        ArrayList arrayList = new ArrayList();
        for (pm pmVar : this.b.values()) {
            if (pmVar.a.equals(str)) {
                arrayList.add(pmVar.d);
            }
        }
        return arrayList;
    }
}