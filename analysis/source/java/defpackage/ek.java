package defpackage;

import android.support.v4.widget.SwipeRefreshLayout;

/* JADX INFO: loaded from: classes.dex */
final class ek implements SwipeRefreshLayout.OnRefreshListener {
    private /* synthetic */ ej a;

    ek(ej ejVar) {
        this.a = ejVar;
    }

    @Override // android.support.v4.widget.SwipeRefreshLayout.OnRefreshListener
    public final void onRefresh() {
        ej ejVar = this.a;
        ejVar.b(ejVar.o);
        this.a.l.setRefreshing(true);
    }
}