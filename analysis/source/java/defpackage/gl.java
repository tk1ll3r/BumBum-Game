package defpackage;

import android.app.Activity;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ListView;
import com.gc.materialdesign.views.ProgressBarCircularIndeterminate;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinSwipeRefreshLayout;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import de.greenrobot.event.EventBus;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class gl extends dq {
    private List i = new ArrayList();
    private ListView j;
    private t k;
    private ScoinSwipeRefreshLayout l;
    private ProgressBarCircularIndeterminate m;
    private View n;
    private View o;
    private ScoinButton p;
    private ScoinTextView q;

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_list_support, viewGroup, false);
        this.p = (ScoinButton) this.a.findViewById(R.id.btn_create);
        this.q = (ScoinTextView) this.a.findViewById(R.id.tv_create);
        this.p.setOnClickListener(new gm(this));
        this.q.setOnClickListener(new gn(this));
        this.j = (ListView) this.a.findViewById(R.id.lv_support);
        this.m = (ProgressBarCircularIndeterminate) this.a.findViewById(R.id.loading);
        this.n = this.a.findViewById(R.id.empty_view);
        this.o = this.a.findViewById(R.id.error_view);
        this.n.setVisibility(8);
        this.o.setVisibility(8);
        this.l = (ScoinSwipeRefreshLayout) this.a.findViewById(R.id.swipe_layout);
        this.l.setColorSchemeResources(R.color.swipe_color_1, R.color.swipe_color_2, R.color.swipe_color_3, R.color.swipe_color_4);
        this.l.setOnRefreshListener(new go(this));
        this.l.setListView(this.j);
        d();
        this.j.setOnItemClickListener(new gp(this));
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("LIST_ISSUE");
    }

    @Override // defpackage.dq
    protected final void b() {
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final void onAttach(Activity activity) {
        super.onAttach(activity);
        EventBus.getDefault().register(this);
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final void onDetach() {
        EventBus.getDefault().unregister(this);
        super.onDetach();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void c() {
        mu.a((Object) this.h);
        d();
    }

    private void d() {
        this.e.i(this.h, this.c.d(), new gq(this), new gr(this));
    }

    public final void onEventMainThread(na naVar) {
        c();
    }
}