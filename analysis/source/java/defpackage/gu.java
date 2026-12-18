package defpackage;

import android.support.v4.widget.SwipeRefreshLayout;

/* JADX INFO: loaded from: classes.dex */
final class gu implements SwipeRefreshLayout.OnRefreshListener {
    private /* synthetic */ gs a;

    gu(gs gsVar) {
        this.a = gsVar;
    }

    @Override // android.support.v4.widget.SwipeRefreshLayout.OnRefreshListener
    public final void onRefresh() {
        gs.a(this.a);
        this.a.l.setRefreshing(true);
    }
}