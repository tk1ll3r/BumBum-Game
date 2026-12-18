package defpackage;

import android.app.Activity;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ListAdapter;
import android.widget.ListView;
import com.android.volley.Response;
import com.gc.materialdesign.views.ProgressBarCircularIndeterminate;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinSwipeRefreshLayout;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class gs extends dq {
    private ListView j;
    private l k;
    private ScoinSwipeRefreshLayout l;
    private ProgressBarCircularIndeterminate m;
    private View n;
    private View o;
    private ScoinButton t;
    private List i = new ArrayList();
    private String p = "";
    private String q = "";
    private String r = "";
    private String s = "";
    private List u = new ArrayList();

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_list_notification, viewGroup, false);
        this.t = (ScoinButton) this.a.findViewById(R.id.btn_contact);
        this.t.setOnClickListener(new gt(this));
        this.j = (ListView) this.a.findViewById(R.id.lv_notification);
        this.m = (ProgressBarCircularIndeterminate) this.a.findViewById(R.id.loading);
        this.n = this.a.findViewById(R.id.empty_view);
        this.n.setVisibility(8);
        this.o = this.a.findViewById(R.id.error_view);
        this.o.setVisibility(8);
        this.l = (ScoinSwipeRefreshLayout) this.a.findViewById(R.id.swipe_layout);
        this.l.setColorSchemeResources(R.color.swipe_color_1, R.color.swipe_color_2, R.color.swipe_color_3, R.color.swipe_color_4);
        this.l.setOnRefreshListener(new gu(this));
        this.l.setListView(this.j);
        c();
        this.j.setOnItemClickListener(new gv(this));
        this.k = new l(this.b, this.u);
        this.j.setAdapter((ListAdapter) this.k);
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("LIST_NOTIFICATION");
    }

    @Override // defpackage.dq
    protected final void b() {
        this.e.d(new hc(this), new hd(this));
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final void onAttach(Activity activity) {
        super.onAttach(activity);
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final void onDetach() {
        super.onDetach();
    }

    private void c() {
        this.e.h(this.h, this.c.d(), new gy(this), new gz(this));
    }

    static /* synthetic */ void a(gs gsVar) {
        mu.a((Object) gsVar.h);
        gsVar.c();
    }

    static /* synthetic */ Response.Listener e(gs gsVar) {
        return new ha(gsVar);
    }

    static /* synthetic */ Response.ErrorListener f(gs gsVar) {
        return new hb(gsVar);
    }

    static /* synthetic */ void o(gs gsVar) {
        gsVar.j.setVisibility(4);
        gsVar.o.setVisibility(4);
        gsVar.n.setVisibility(0);
        gsVar.m.setVisibility(4);
    }

    static /* synthetic */ void p(gs gsVar) {
        gsVar.j.setVisibility(0);
        gsVar.n.setVisibility(4);
        gsVar.o.setVisibility(4);
        gsVar.m.setVisibility(4);
    }
}