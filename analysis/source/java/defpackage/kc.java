package defpackage;

import android.content.Intent;
import android.content.res.Resources;
import android.net.Uri;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AdapterView;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.ListAdapter;
import android.widget.ListView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class kc extends dq implements View.OnClickListener, AdapterView.OnItemClickListener {
    private ScoinTextView i;
    private ArrayList j;
    private ListView k;
    private c m;
    private nw n;
    private Resources o;
    private ImageButton p;
    private ImageButton q;
    private Bundle s;
    private ImageButton t;
    private LinearLayout u;
    private List l = new ArrayList();
    private String r = "";
    private List v = new ArrayList();

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_scoin_payment, viewGroup, false);
        this.i = (ScoinTextView) this.a.findViewById(R.id.txt_balance);
        this.u = (LinearLayout) this.a.findViewById(R.id.policy_info_container);
        this.k = (ListView) this.a.findViewById(R.id.list_scoin_amount);
        this.p = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.q = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.t = (ImageButton) this.a.findViewById(R.id.btn_topup_scoin);
        this.p.setOnClickListener(this);
        this.q.setOnClickListener(this);
        this.t.setOnClickListener(this);
        if (getArguments() != null) {
            this.s = getArguments();
            if (this.s.containsKey("com.vtcmobile.gamesdk.partner.info")) {
                this.r = this.s.getString("com.vtcmobile.gamesdk.partner.info");
            }
            if (this.s.containsKey("icon")) {
                this.n = (nw) this.s.getParcelable("icon");
            }
            if (this.s.containsKey("com.vtcmobile.gamesdk.payment.scoin")) {
                this.j = this.s.getParcelableArrayList("com.vtcmobile.gamesdk.payment.scoin");
            }
        }
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        this.o = this.b.getResources();
        ms.a("PAYMENT_SCOIN");
    }

    @Override // defpackage.dq
    protected final void b() {
        for (od odVar : this.j) {
            for (ny nyVar : odVar.b) {
                oa oaVar = new oa();
                oaVar.d = "scoin";
                oaVar.b = (int) nyVar.a;
                oaVar.e = odVar.a;
                oaVar.c = String.valueOf(nyVar.b);
                this.l.add(oaVar);
            }
        }
        this.m = new c(this.n, this.b, this.l);
        this.k.setAdapter((ListAdapter) this.m);
        this.k.setOnItemClickListener(this);
        this.e.b(this.h, this.c.k(), new kg(this), new kh(this));
        if (this.e == null) {
            return;
        }
        this.e.m(this.h, "scoin", new ki(this), new kj(this));
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_back) {
            getFragmentManager().popBackStack();
            return;
        }
        if (id == R.id.btn_close) {
            getActivity().finish();
        } else if (id == R.id.btn_topup_scoin) {
            try {
                startActivity(new Intent("android.intent.action.VIEW", Uri.parse("http://scoin.vn/nap-tien")));
            } catch (Exception e) {
            }
        }
    }

    @Override // android.widget.AdapterView.OnItemClickListener
    public final void onItemClick(AdapterView adapterView, View view, int i, long j) {
        a("", false);
        oa oaVar = (oa) this.l.get(i);
        this.k.setEnabled(false);
        this.e.c(this.h, this.c.k(), this.r, String.valueOf(oaVar.b), new kd(this, oaVar.c, this.n.b), new kf(this));
    }
}