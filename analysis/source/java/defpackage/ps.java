package defpackage;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class ps {
    public List a = new ArrayList();

    public final void a(pq pqVar) {
        this.a.add(pqVar);
    }

    public final boolean a() {
        boolean zA = true;
        Iterator it = this.a.iterator();
        while (true) {
            boolean z = zA;
            if (it.hasNext()) {
                zA = ((pq) it.next()).a() & z;
            } else {
                return z;
            }
        }
    }
}