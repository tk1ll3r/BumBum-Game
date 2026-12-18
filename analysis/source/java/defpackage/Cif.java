package defpackage;

import android.app.Activity;
import android.content.res.Resources;
import android.os.Bundle;
import android.os.Parcelable;
import android.support.v4.app.Fragment;
import android.support.v4.app.FragmentTransaction;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AdapterView;
import android.widget.ImageButton;
import android.widget.ListAdapter;
import android.widget.ListView;
import android.widget.Toast;
import com.google.android.gms.common.GooglePlayServicesUtil;
import com.vtcmobile.gamesdk.R;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: renamed from: if, reason: invalid class name */
/* JADX INFO: loaded from: classes.dex */
public final class Cif extends dq implements View.OnClickListener, AdapterView.OnItemClickListener {
    private List i;
    private nw j;
    private ImageButton k;
    private ImageButton l;
    private ListView m;
    private m n;
    private al p;
    private Resources q;
    private Bundle s;
    private List o = new ArrayList();
    private String r = "";

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_payment, (ViewGroup) null);
        this.m = (ListView) this.a.findViewById(R.id.list_payment_method);
        this.k = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.l = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.k.setVisibility(4);
        this.d = new mt(this.b);
        this.n = new m(this.b, this.o);
        this.k.setOnClickListener(this);
        this.l.setOnClickListener(this);
        this.m.addHeaderView(new View(this.b), null, true);
        this.m.setAdapter((ListAdapter) this.n);
        this.m.setOnItemClickListener(this);
        return this.a;
    }

    @Override // defpackage.dq
    protected final void b() {
    }

    @Override // android.widget.AdapterView.OnItemClickListener
    public final void onItemClick(AdapterView adapterView, View view, int i, long j) {
        String str = ((nk) adapterView.getItemAtPosition(i)).b;
        if (str.equalsIgnoreCase(this.q.getString(R.string.payment_method_sms))) {
            c();
            return;
        }
        if (str.equalsIgnoreCase(this.q.getString(R.string.payment_method_card))) {
            d();
            return;
        }
        if (str.equalsIgnoreCase(this.q.getString(R.string.payment_method_bank))) {
            e();
        } else if (str.equalsIgnoreCase(this.q.getString(R.string.payment_method_gp))) {
            f();
        } else {
            if (!str.equalsIgnoreCase(this.q.getString(R.string.payment_method_scoin))) {
                return;
            }
            g();
        }
    }

    private void c() {
        js jsVar = new js();
        Bundle bundle = new Bundle();
        bundle.putString("com.vtcmobile.gamesdk.pref.apikey", this.c.g());
        bundle.putString("com.vtcmobile.gamesdk.pref.sb_apikey", this.c.h());
        bundle.putParcelable("icon", this.j);
        bundle.putString("com.vtcmobile.gamesdk.partner.info", this.r);
        jsVar.setArguments(bundle);
        a(jsVar);
    }

    private void d() {
        dr drVar = new dr();
        ob obVar = null;
        for (ob obVar2 : this.i) {
            if (TextUtils.equals(obVar2.a, "PAYMENT_CARD")) {
                obVar = obVar2;
            }
        }
        ArrayList<? extends Parcelable> arrayList = obVar.c;
        Bundle bundle = new Bundle();
        bundle.putParcelableArrayList("com.vtcmobile.gamesdk.payment.card", arrayList);
        bundle.putString("com.vtcmobile.gamesdk.pref.apikey", this.c.g());
        bundle.putString("com.vtcmobile.gamesdk.pref.sb_apikey", this.c.h());
        bundle.putParcelable("icon", this.j);
        bundle.putString("com.vtcmobile.gamesdk.partner.info", this.r);
        bundle.putString("com.vtcmobile.gamesdk.payment.notice", obVar.b);
        drVar.setArguments(bundle);
        a(drVar);
    }

    private void e() {
        a(new dp());
    }

    private void g() {
        Bundle bundle = new Bundle();
        ob obVar = null;
        for (ob obVar2 : this.i) {
            if (TextUtils.equals(obVar2.a, "PAYMENT_SCOIN")) {
                obVar = obVar2;
            }
        }
        bundle.putParcelableArrayList("com.vtcmobile.gamesdk.payment.scoin", obVar.c);
        bundle.putString("com.vtcmobile.gamesdk.pref.apikey", this.c.g());
        bundle.putString("com.vtcmobile.gamesdk.pref.sb_apikey", this.c.h());
        bundle.putParcelable("icon", this.j);
        kc kcVar = new kc();
        bundle.putString("com.vtcmobile.gamesdk.partner.info", this.r);
        kcVar.setArguments(bundle);
        a(kcVar);
    }

    private void a(Fragment fragment) {
        FragmentTransaction fragmentTransactionBeginTransaction = getFragmentManager().beginTransaction();
        fragmentTransactionBeginTransaction.setTransition(4099);
        fragmentTransactionBeginTransaction.replace(R.id.container, fragment);
        fragmentTransactionBeginTransaction.addToBackStack(null);
        fragmentTransactionBeginTransaction.commit();
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        if (view.getId() == R.id.btn_close) {
            getActivity().finish();
        }
    }

    @Override // defpackage.dq
    protected final void a() {
        if (getArguments() != null) {
            this.s = getArguments();
            if (this.s.containsKey("com.vtcmobile.gamesdk.partner.info")) {
                this.r = this.s.getString("com.vtcmobile.gamesdk.partner.info");
            }
        }
        this.q = this.b.getResources();
        a("", false);
        this.e.a(new ig(this), new ih(this));
    }

    private void f() {
        boolean z;
        int iIsGooglePlayServicesAvailable = GooglePlayServicesUtil.isGooglePlayServicesAvailable(this.b);
        if (iIsGooglePlayServicesAvailable != 0) {
            if (!GooglePlayServicesUtil.isUserRecoverableError(iIsGooglePlayServicesAvailable)) {
                d.a(this.b, this.b.getString(R.string.notify_device_not_support));
            } else {
                GooglePlayServicesUtil.getErrorDialog(iIsGooglePlayServicesAvailable, getActivity(), 1001).show();
            }
            z = false;
        } else {
            z = true;
        }
        if (z) {
            ob obVar = null;
            for (ob obVar2 : this.i) {
                if (TextUtils.equals(obVar2.a, "PAYMENT_GOOGLE_PLAY")) {
                    obVar = obVar2;
                }
            }
            ArrayList<? extends Parcelable> arrayList = obVar.d;
            Bundle bundle = new Bundle();
            bundle.putParcelableArrayList("com.vtcmobile.gamesdk.payment.gp", arrayList);
            bundle.putString("com.vtcmobile.gamesdk.pref.apikey", this.c.g());
            bundle.putString("com.vtcmobile.gamesdk.pref.sb_apikey", this.c.h());
            bundle.putParcelable("icon", this.j);
            bundle.putString("com.vtcmobile.gamesdk.partner.info", this.r);
            fl flVar = new fl();
            flVar.setArguments(bundle);
            a(flVar);
        }
    }

    static /* synthetic */ void a(Cif cif, String str) {
        if (TextUtils.equals(cif.p.e, "InReview")) {
            if (TextUtils.equals(str, "PAYMENT_GOOGLE_PLAY")) {
                cif.f();
                return;
            } else {
                Toast.makeText(cif.b, cif.b.getString(R.string.notify_payment_maintain), 1).show();
                ((Activity) cif.b).finish();
                return;
            }
        }
        if (TextUtils.equals(str, "PAYMENT_SMS")) {
            cif.c();
            return;
        }
        if (TextUtils.equals(str, "PAYMENT_CARD")) {
            cif.d();
            return;
        }
        if (TextUtils.equals(str, "PAYMENT_BANKING")) {
            cif.e();
        } else if (TextUtils.equals(str, "PAYMENT_GOOGLE_PLAY")) {
            cif.f();
        } else {
            if (!TextUtils.equals(str, "PAYMENT_SCOIN")) {
                return;
            }
            cif.g();
        }
    }

    static /* synthetic */ void c(Cif cif) {
        try {
            if (TextUtils.equals(cif.p.e, "InReview")) {
                Iterator it = cif.i.iterator();
                while (it.hasNext()) {
                    if (TextUtils.equals("PAYMENT_GOOGLE_PLAY", ((ob) it.next()).a)) {
                        cif.o.add(new nk(R.drawable.ic_payment_ggplay, cif.q.getString(R.string.payment_method_gp)));
                    }
                    if (cif.o.size() == 0) {
                        Toast.makeText(cif.b, cif.b.getString(R.string.notify_payment_maintain), 1).show();
                        ((Activity) cif.b).finish();
                    }
                }
            } else {
                for (ob obVar : cif.i) {
                    if (TextUtils.equals("PAYMENT_CARD", obVar.a)) {
                        cif.o.add(new nk(R.drawable.ic_payment_card, cif.q.getString(R.string.payment_method_card)));
                    }
                    if (TextUtils.equals("PAYMENT_SCOIN", obVar.a)) {
                        cif.o.add(new nk(R.drawable.ic_payment_scoin, cif.q.getString(R.string.payment_method_scoin)));
                    }
                    if (TextUtils.equals("PAYMENT_SMS", obVar.a)) {
                        cif.o.add(new nk(R.drawable.ic_payment_sms, cif.q.getString(R.string.payment_method_sms)));
                    }
                    if (TextUtils.equals("PAYMENT_INTERNET_BANKING", obVar.a)) {
                        cif.o.add(new nk(R.drawable.ic_payment_bank, cif.q.getString(R.string.payment_method_bank)));
                    }
                    if (TextUtils.equals("PAYMENT_GOOGLE_PLAY", obVar.a)) {
                        cif.o.add(new nk(R.drawable.ic_payment_ggplay, cif.q.getString(R.string.payment_method_gp)));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        if (cif.n == null) {
            return;
        }
        cif.n.notifyDataSetChanged();
    }
}