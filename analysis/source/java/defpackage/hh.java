package defpackage;

import android.accounts.Account;
import android.accounts.AccountManager;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.Intent;
import android.graphics.PorterDuff;
import android.os.Bundle;
import android.support.v4.app.FragmentTransaction;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import android.widget.TextView;
import com.android.volley.Response;
import com.facebook.CallbackManager;
import com.facebook.FacebookSdk;
import com.facebook.login.widget.LoginButton;
import com.google.android.gms.gcm.GoogleCloudMessaging;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.ScoinSession;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes.dex */
public final class hh extends dq implements View.OnClickListener, View.OnTouchListener {
    private String A = "827172640311";
    private Bundle B;
    private CallbackManager C;
    private ScoinEditText i;
    private ScoinEditText j;
    private ScoinButton k;
    private ScoinButton l;
    private ImageButton m;
    private ImageButton n;
    private TextView o;
    private TextView p;
    private ImageButton q;
    private ImageButton r;
    private LoginButton s;
    private ImageButton t;
    private ArrayList u;
    private ps v;
    private String w;
    private AccountManager x;
    private GoogleCloudMessaging y;
    private String z;

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_login, viewGroup, false);
        this.i = (ScoinEditText) this.a.findViewById(R.id.edt_username);
        this.j = (ScoinEditText) this.a.findViewById(R.id.edt_password);
        this.k = (ScoinButton) this.a.findViewById(R.id.btn_login);
        this.m = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.n = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.l = (ScoinButton) this.a.findViewById(R.id.btn_quick_login);
        this.q = (ImageButton) this.a.findViewById(R.id.btn_gg);
        this.r = (ImageButton) this.a.findViewById(R.id.btn_fb);
        this.t = (ImageButton) this.a.findViewById(R.id.btn_vtcid);
        this.s = (LoginButton) this.a.findViewById(R.id.login_button);
        this.s.setReadPermissions("email", "public_profile");
        this.s.setFragment(this);
        this.C = CallbackManager.Factory.create();
        this.s.registerCallback(this.C, new hi(this));
        this.o = (TextView) this.a.findViewById(R.id.txt_forgot_pass);
        this.p = (TextView) this.a.findViewById(R.id.txt_register);
        this.m.setVisibility(4);
        if (this.u != null) {
            if (this.u.contains("LOGIN_FAST")) {
                this.l.setVisibility(0);
                this.l.setOnClickListener(this);
            } else {
                this.l.setVisibility(4);
            }
            if (this.u.contains("LOGIN_GG")) {
                this.q.setVisibility(0);
                this.q.setOnClickListener(this);
                this.q.setOnTouchListener(this);
            } else {
                this.q.setVisibility(4);
            }
            if (this.u.contains("LOGIN_FB")) {
                this.r.setVisibility(0);
                this.r.setOnClickListener(this);
                this.r.setOnTouchListener(this);
            } else {
                this.r.setVisibility(8);
            }
            if (this.u.contains("LOGIN_VTCID")) {
                this.t.setVisibility(0);
                this.t.setOnClickListener(this);
                this.t.setOnTouchListener(this);
            } else {
                this.t.setVisibility(4);
            }
        }
        this.k.setOnClickListener(this);
        this.o.setOnClickListener(this);
        this.p.setOnClickListener(this);
        this.n.setOnClickListener(this);
        return this.a;
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        FacebookSdk.sdkInitialize(this.b.getApplicationContext());
    }

    @Override // defpackage.dq
    protected final void a() {
        ((TextView) this.g.findViewById(R.id.progress_dialog_msg)).setText(this.b.getString(R.string.logging_in));
        if (getArguments() != null) {
            this.B = getArguments();
            if (this.B.containsKey("com.vtcmobile.gamesdk.login.methods")) {
                this.u = this.B.getStringArrayList("com.vtcmobile.gamesdk.login.methods");
            }
        }
        this.x = AccountManager.get(this.b);
        pp.b(this.b);
    }

    @Override // defpackage.dq
    protected final void b() {
        this.v = new ps();
        pt ptVar = new pt(this.i);
        ptVar.a(new py(this.b));
        pt ptVar2 = new pt(this.j);
        ptVar2.a(new py(this.b));
        this.v.a(ptVar);
        this.v.a(ptVar2);
        ms.a("LOGIN");
    }

    @Override // android.support.v4.app.Fragment
    public final void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        this.C.onActivityResult(i, i2, intent);
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_login) {
            if (this.v.a()) {
                a("", true);
                ms.a("LOGIN_SCOIN", "START", "");
                this.e.a(this.h, this.i.getText().toString().trim(), this.j.getText().toString(), c(), d());
                return;
            }
            return;
        }
        if (id == R.id.btn_quick_login) {
            a("", true);
            this.e.a(this.h, c(), d());
            ms.a("LOGIN_QUICK", "START", "");
            return;
        }
        if (id == R.id.btn_gg) {
            if (pp.b((Activity) getActivity())) {
                ms.a("LOGIN_GG", "START", "");
                Account[] accountArrA = pp.a(this.x);
                String[] strArrA = pp.a(accountArrA);
                AlertDialog.Builder builder = new AlertDialog.Builder(this.b);
                builder.setTitle(this.b.getString(R.string.title_gg_dialog));
                builder.setItems(strArrA, new ht(this, accountArrA));
                builder.show();
                return;
            }
            return;
        }
        if (id == R.id.txt_register) {
            ii iiVar = new ii();
            FragmentTransaction fragmentTransactionBeginTransaction = getFragmentManager().beginTransaction();
            fragmentTransactionBeginTransaction.replace(R.id.container, iiVar);
            fragmentTransactionBeginTransaction.addToBackStack(null);
            fragmentTransactionBeginTransaction.commit();
            return;
        }
        if (id == R.id.txt_forgot_pass) {
            fe feVar = new fe();
            FragmentTransaction fragmentTransactionBeginTransaction2 = getFragmentManager().beginTransaction();
            fragmentTransactionBeginTransaction2.replace(R.id.container, feVar);
            fragmentTransactionBeginTransaction2.addToBackStack(null);
            fragmentTransactionBeginTransaction2.commit();
            return;
        }
        if (id == R.id.btn_close) {
            getActivity().finish();
            return;
        }
        if (id == R.id.btn_vtcid) {
            he heVar = new he();
            FragmentTransaction fragmentTransactionBeginTransaction3 = getFragmentManager().beginTransaction();
            fragmentTransactionBeginTransaction3.replace(R.id.container, heVar);
            fragmentTransactionBeginTransaction3.addToBackStack(null);
            fragmentTransactionBeginTransaction3.commit();
            return;
        }
        if (id == R.id.btn_fb) {
            this.s.performClick();
        }
    }

    @Override // android.view.View.OnTouchListener
    public final boolean onTouch(View view, MotionEvent motionEvent) {
        ImageButton imageButton = (ImageButton) view;
        switch (motionEvent.getAction()) {
            case 0:
                imageButton.getBackground().setColorFilter(this.b.getResources().getColor(R.color.black_trans), PorterDuff.Mode.SRC_ATOP);
                break;
            case 1:
                imageButton.getBackground().clearColorFilter();
                break;
        }
        return false;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Response.Listener c() {
        return new hu(this);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Response.ErrorListener d() {
        return new hx(this);
    }

    @Override // android.support.v4.app.Fragment
    public final void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        switch (i) {
            case 108:
                if (iArr.length > 0 && iArr[0] == 0) {
                    ms.a("LOGIN_GG", "START", "");
                    Account[] accountArrA = pp.a(this.x);
                    String[] strArrA = pp.a(accountArrA);
                    AlertDialog.Builder builder = new AlertDialog.Builder(this.b);
                    builder.setTitle(this.b.getString(R.string.title_gg_dialog));
                    builder.setItems(strArrA, new hq(this, accountArrA));
                    builder.show();
                } else {
                    d.a(this.b, "Thông báo", "Xin vui lòng cấp quyền cho ứng dụng", new hr(this));
                }
                break;
        }
    }

    static /* synthetic */ Response.Listener b(hh hhVar) {
        return new id(hhVar);
    }

    static /* synthetic */ Response.ErrorListener c(hh hhVar) {
        return new hk(hhVar);
    }

    static /* synthetic */ Response.Listener d(hh hhVar) {
        return new hy(hhVar);
    }

    static /* synthetic */ Response.ErrorListener e(hh hhVar) {
        return new ia(hhVar);
    }

    static /* synthetic */ Response.Listener g(hh hhVar) {
        return new ib(hhVar);
    }

    static /* synthetic */ Response.ErrorListener h(hh hhVar) {
        return new ic(hhVar);
    }

    static /* synthetic */ void a(hh hhVar, String str, String str2) {
        String str3;
        if (pp.h(hhVar.b)) {
            hhVar.y = GoogleCloudMessaging.getInstance(hhVar.b);
            Context context = hhVar.b;
            hhVar.z = hhVar.c.n();
            if (TextUtils.isEmpty(hhVar.z)) {
                Log.i(hhVar.h, "Registration not found.");
                str3 = "";
            } else if (hhVar.c.o() != pp.c(context)) {
                Log.i(hhVar.h, "App version changed.");
                str3 = "";
            } else {
                str3 = hhVar.z;
            }
            if (!TextUtils.isEmpty(str3)) {
                return;
            }
            new hn(hhVar).execute(str, str2);
            return;
        }
        Log.i(hhVar.h, "No valid Google Play Services APK found.");
    }

    static /* synthetic */ Response.Listener a(hh hhVar, ScoinSession scoinSession) {
        return new hl(hhVar, scoinSession);
    }

    static /* synthetic */ Response.ErrorListener b(hh hhVar, ScoinSession scoinSession) {
        return new hm(hhVar, scoinSession);
    }

    static /* synthetic */ void c(hh hhVar, ScoinSession scoinSession) {
        cu cuVar = new cu();
        FragmentTransaction fragmentTransactionBeginTransaction = hhVar.getFragmentManager().beginTransaction();
        Bundle bundle = new Bundle();
        bundle.putSerializable("com.vtcmobile.gamesdk.update_type", oq.LOGIN);
        bundle.putParcelable("com.vtcmobile.gamesdk.user", scoinSession);
        cuVar.setArguments(bundle);
        fragmentTransactionBeginTransaction.replace(R.id.container, cuVar);
        fragmentTransactionBeginTransaction.addToBackStack(null);
        fragmentTransactionBeginTransaction.commit();
    }

    static /* synthetic */ void a(hh hhVar, Context context, String str) {
        int iC = pp.c(context);
        Log.i(hhVar.h, "Saving regId on app version " + iC);
        hhVar.c.b(iC);
        hhVar.c.h(str);
    }
}