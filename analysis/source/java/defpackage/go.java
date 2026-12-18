package defpackage;

import android.support.v4.widget.SwipeRefreshLayout;

/* JADX INFO: loaded from: classes.dex */
final class go implements SwipeRefreshLayout.OnRefreshListener {
    private /* synthetic */ gl a;

    go(gl glVar) {
        this.a = glVar;
    }

    @Override // android.support.v4.widget.SwipeRefreshLayout.OnRefreshListener
    public final void onRefresh() {
        this.a.c();
        this.a.l.setRefreshing(true);
    }
}