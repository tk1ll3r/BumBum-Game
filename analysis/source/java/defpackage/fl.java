package defpackage;

import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AdapterView;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.ListAdapter;
import android.widget.ListView;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.R;
import com.wsg.dnd.AndroidHelper;
import com.wsg.dnd.sdk.AbstractSdk;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class fl extends dq implements View.OnClickListener, AdapterView.OnItemClickListener {
    private List l;
    private nw m;
    private ListView n;
    private c o;
    private ImageButton q;
    private ImageButton r;
    private oy s;
    private Bundle u;
    private LinearLayout v;
    private List p = new ArrayList();
    private String t = "";
    private List w = new ArrayList();
    final ArrayList i = new ArrayList();
    pj j = new fm(this);
    pf k = new fp(this);
    private ph x = new fr(this);

    @Override // defpackage.dq
    protected final void a() {
        String strC = c();
        if (getArguments() != null) {
            this.u = getArguments();
            if (this.u.containsKey("com.vtcmobile.gamesdk.partner.info")) {
                this.t = this.u.getString("com.vtcmobile.gamesdk.partner.info");
            }
            if (this.u.containsKey("com.vtcmobile.gamesdk.payment.gp")) {
                this.l = this.u.getParcelableArrayList("com.vtcmobile.gamesdk.payment.gp");
            }
            if (this.u.containsKey("icon")) {
                this.m = (nw) this.u.getParcelable("icon");
            }
        }
        ms.a("PAYMENT_INAPP");
        this.b.getResources();
        Iterator it = this.l.iterator();
        while (it.hasNext()) {
            this.i.add(((ne) it.next()).a);
        }
        this.d.a(this.h, "Creating IAB helper.");
        this.s = new oy(getActivity(), strC);
        oy oyVar = this.s;
        oyVar.a();
        oyVar.a = true;
        a("", false);
        this.d.a(this.h, "Starting setup.");
        oy oyVar2 = this.s;
        fs fsVar = new fs(this);
        oyVar2.a();
        if (oyVar2.b) {
            throw new IllegalStateException("IAB helper is already set up.");
        }
        oyVar2.c("Starting in-app billing setup.");
        oyVar2.h = new oz(oyVar2, fsVar);
        Intent intent = new Intent("com.android.vending.billing.InAppBillingService.BIND");
        intent.setPackage("com.android.vending");
        if (!oyVar2.f.getPackageManager().queryIntentServices(intent, 0).isEmpty()) {
            oyVar2.f.bindService(intent, oyVar2.h, 1);
        } else {
            fsVar.a(new pk(3, "Billing service unavailable on device."));
        }
    }

    private String c() {
        try {
            Bundle bundle = this.b.getPackageManager().getApplicationInfo(this.b.getPackageName(), 128).metaData;
            if (bundle == null) {
                return "";
            }
            String string = bundle.getString("ggkey");
            if (!TextUtils.isEmpty(string)) {
                return new StringBuilder(string).reverse().toString();
            }
            return string;
        } catch (PackageManager.NameNotFoundException e) {
            Log.e(this.h, "Cant load meta-data, NameNotFound: " + e.getMessage());
            return "";
        } catch (NullPointerException e2) {
            Log.e(this.h, "Cant to load meta-data, NullPointer: " + e2.getMessage());
            return "";
        }
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final void onDestroy() {
        super.onDestroy();
        this.d.a(this.h, "Destroying helper.");
        if (this.s != null) {
            oy oyVar = this.s;
            oyVar.c("Disposing.");
            oyVar.b = false;
            if (oyVar.h != null) {
                oyVar.c("Unbinding from service.");
                if (oyVar.f != null) {
                    oyVar.f.unbindService(oyVar.h);
                }
            }
            oyVar.c = true;
            oyVar.f = null;
            oyVar.h = null;
            oyVar.g = null;
            oyVar.i = null;
            this.s = null;
        }
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_inapp_purchase, (ViewGroup) null);
        this.n = (ListView) this.a.findViewById(R.id.list_ggplay_amount);
        this.o = new c(this.m, this.b, this.p);
        this.n.setAdapter((ListAdapter) this.o);
        this.n.setOnItemClickListener(this);
        this.v = (LinearLayout) this.a.findViewById(R.id.policy_info_container);
        this.q = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.r = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.q.setOnClickListener(this);
        this.r.setOnClickListener(this);
        return this.a;
    }

    @Override // android.widget.AdapterView.OnItemClickListener
    public final void onItemClick(AdapterView adapterView, View view, int i, long j) {
        ne neVar = (ne) this.l.get(i);
        if (!this.s.e) {
            this.s.a(getActivity(), neVar.a, "inapp", AndroidHelper.EXITGAME, this.x, "");
        }
        ms.a("INAPP_PURCHASE", "START", "ITEM: " + neVar.a + "  AMOUNT: " + neVar.b);
    }

    @Override // android.support.v4.app.Fragment
    public final void onActivityResult(int i, int i2, Intent intent) {
        this.d.a(this.h, "onActivityResult(" + i + AbstractSdk.SPLIT_CHAR2 + i2 + AbstractSdk.SPLIT_CHAR2 + intent);
        if (this.s != null) {
            if (!this.s.a(i, i2, intent)) {
                super.onActivityResult(i, i2, intent);
            } else {
                this.d.a(this.h, "onActivityResult handled by IABUtil.");
            }
        }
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

    @Override // defpackage.dq
    protected final void b() {
        if (this.e == null) {
            return;
        }
        this.e.m(this.h, "inapp", new fn(this), new fo(this));
    }

    static /* synthetic */ Response.Listener e(fl flVar) {
        return new ft(flVar);
    }

    static /* synthetic */ Response.ErrorListener f(fl flVar) {
        return new fu(flVar);
    }

    static /* synthetic */ Response.Listener a(fl flVar, String str, String str2) {
        return new fv(flVar, str, str2);
    }

    static /* synthetic */ Response.ErrorListener i(fl flVar) {
        return new fx(flVar);
    }
}