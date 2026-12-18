package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.content.res.Resources;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AdapterView;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.ListView;
import android.widget.Spinner;
import com.vtcmobile.gamesdk.R;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class js extends dq implements View.OnClickListener, AdapterView.OnItemClickListener, AdapterView.OnItemSelectedListener {
    private Spinner i;
    private ImageButton j;
    private ImageButton k;
    private List m;
    private o n;
    private c o;
    private ListView p;
    private nw q;
    private Resources r;
    private Bundle t;
    private LinearLayout u;
    private List l = new ArrayList();
    private String s = "";
    private List v = new ArrayList();

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_sms_payment, viewGroup, false);
        this.j = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.k = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.p = (ListView) this.a.findViewById(R.id.list_sms_amount);
        this.u = (LinearLayout) this.a.findViewById(R.id.policy_info_container);
        this.i = (Spinner) this.a.findViewById(R.id.spn_card);
        this.j.setOnClickListener(this);
        this.k.setOnClickListener(this);
        this.i.setOnItemSelectedListener(this);
        this.p.setOnItemClickListener(this);
        return this.a;
    }

    @Override // android.support.v4.app.Fragment
    public final void onResume() {
        super.onResume();
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_back) {
            getFragmentManager().popBackStack();
        } else if (id == R.id.btn_close) {
            getActivity().finish();
        }
    }

    @Override // android.widget.AdapterView.OnItemSelectedListener
    public final void onItemSelected(AdapterView adapterView, View view, int i, long j) {
        if (this.m != null && this.m.size() > 0 && i != this.m.size()) {
            nq nqVar = (nq) this.m.get(i);
            this.l.clear();
            for (nm nmVar : nqVar.b) {
                oa oaVar = new oa();
                oaVar.d = "sms";
                oaVar.b = nmVar.c;
                oaVar.e = nmVar.e;
                oaVar.a = nmVar.b;
                oaVar.c = String.valueOf(nmVar.d);
                oaVar.f = nmVar.a;
                oaVar.g = nmVar.f;
                this.l.add(oaVar);
            }
            this.o.notifyDataSetChanged();
        }
    }

    @Override // android.widget.AdapterView.OnItemSelectedListener
    public final void onNothingSelected(AdapterView adapterView) {
    }

    @Override // android.widget.AdapterView.OnItemClickListener
    public final void onItemClick(AdapterView adapterView, View view, int i, long j) {
        oa oaVar = (oa) this.l.get(i);
        if (pp.f(this.b)) {
            if (!((Activity) this.b).isFinishing()) {
                this.f.show();
                this.f.setContentView(this.g);
            }
            Intent intent = new Intent("android.intent.action.VIEW");
            intent.putExtra("address", oaVar.a);
            intent.putExtra("sms_body", oaVar.f);
            intent.setType("vnd.android-dir/mms-sms");
            this.b.startActivity(intent);
            new mv(this.e, oaVar.g, new jv(this)).execute(this.c.k(), this.s);
            return;
        }
        d.b(this.b, this.r.getString(R.string.error), this.r.getString(R.string.error_cant_send_sms), new jz(this));
    }

    @Override // defpackage.dq
    protected final void a() {
        if (getArguments() != null) {
            this.t = getArguments();
            if (this.t.containsKey("com.vtcmobile.gamesdk.partner.info")) {
                this.s = this.t.getString("com.vtcmobile.gamesdk.partner.info");
            }
            if (this.t.containsKey("icon")) {
                this.q = (nw) this.t.getParcelable("icon");
            }
        }
        this.r = this.b.getResources();
        this.o = new c(this.q, this.b, this.l);
        ms.a("PAYMENT_SMS");
    }

    @Override // defpackage.dq
    protected final void b() {
        this.l.clear();
        a("", true);
        this.o.notifyDataSetChanged();
        this.e.e(this.h, this.c.k(), this.s, new jt(this), new ju(this));
        if (this.e == null) {
            return;
        }
        this.e.m(this.h, "sms", new ka(this), new kb(this));
    }
}