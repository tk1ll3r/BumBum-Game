package defpackage;

import android.content.Context;
import android.os.Bundle;
import android.support.v4.app.FragmentTransaction;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import android.widget.TextView;
import com.android.volley.Response;
import com.google.android.gms.gcm.GoogleCloudMessaging;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.ScoinSession;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;

/* JADX INFO: loaded from: classes.dex */
public final class ii extends dq implements View.OnClickListener {
    private ScoinEditText i;
    private ScoinEditText j;
    private ScoinButton k;
    private ImageButton l;
    private ImageButton m;
    private TextView n;
    private ps o;
    private GoogleCloudMessaging r;
    private String s;
    private String p = "";
    private String q = "";
    private String t = "827172640311";

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_register, viewGroup, false);
        this.i = (ScoinEditText) this.a.findViewById(R.id.edt_username);
        this.j = (ScoinEditText) this.a.findViewById(R.id.edt_password);
        this.k = (ScoinButton) this.a.findViewById(R.id.btn_register);
        this.l = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.m = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.n = (TextView) this.a.findViewById(R.id.lbl);
        this.k.setOnClickListener(this);
        this.n.setOnClickListener(this);
        this.l.setOnClickListener(this);
        this.m.setOnClickListener(this);
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("REGISTER");
    }

    /* JADX WARN: Type inference fix 'apply assigned field type' failed
    java.lang.UnsupportedOperationException: ArgType.getObject(), call class: class jadx.core.dex.instructions.args.ArgType$UnknownArg
    	at jadx.core.dex.instructions.args.ArgType.getObject(ArgType.java:596)
    	at jadx.core.dex.attributes.nodes.ClassTypeVarsAttr.getTypeVarsMapFor(ClassTypeVarsAttr.java:35)
    	at jadx.core.dex.nodes.utils.TypeUtils.replaceClassGenerics(TypeUtils.java:177)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.insertExplicitUseCast(FixTypesVisitor.java:397)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.tryFieldTypeWithNewCasts(FixTypesVisitor.java:359)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.applyFieldType(FixTypesVisitor.java:309)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.visit(FixTypesVisitor.java:94)
     */
    @Override // defpackage.dq
    protected final void b() {
        this.o = new ps();
        pt ptVar = new pt(this.i);
        ptVar.a(new py(this.b));
        qa qaVar = new qa(this.b, R.string.validator_user_name_string_length);
        qaVar.b("^[A-Za-z0-9._]{4,30}$");
        ptVar.a(qaVar);
        pt ptVar2 = new pt(this.j);
        ptVar2.a(new py(this.b));
        qa qaVar2 = new qa(this.b, R.string.validator_string_length);
        qaVar2.b("^.{6,16}$");
        ptVar2.a(qaVar2);
        ptVar2.a(new qb(this.b));
        this.o.a(ptVar);
        this.o.a(ptVar2);
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_register) {
            if (this.o.a()) {
                ms.a("REGISTER", "START", "");
                a("", true);
                this.p = this.i.getText().toString();
                this.q = this.j.getText().toString();
                this.e.b(this.h, this.p.trim(), this.q, new ij(this), new im(this));
                return;
            }
            return;
        }
        if (id == R.id.lbl) {
            getFragmentManager().popBackStack();
        } else if (id == R.id.btn_back) {
            getFragmentManager().popBackStack();
        } else if (id == R.id.btn_close) {
            getActivity().finish();
        }
    }

    static /* synthetic */ Response.Listener a(ii iiVar) {
        return new in(iiVar);
    }

    static /* synthetic */ Response.ErrorListener b(ii iiVar) {
        return new io(iiVar);
    }

    static /* synthetic */ void a(ii iiVar, String str, String str2) {
        String str3;
        if (pp.h(iiVar.b)) {
            iiVar.r = GoogleCloudMessaging.getInstance(iiVar.b);
            Context context = iiVar.b;
            iiVar.s = iiVar.c.n();
            if (TextUtils.isEmpty(iiVar.s)) {
                Log.i(iiVar.h, "Registration not found.");
                str3 = "";
            } else if (iiVar.c.o() != pp.c(context)) {
                Log.i(iiVar.h, "App version changed.");
                str3 = "";
            } else {
                str3 = iiVar.s;
            }
            if (!TextUtils.isEmpty(str3)) {
                return;
            }
            new ip(iiVar).execute(str, str2);
            return;
        }
        Log.i(iiVar.h, "No valid Google Play Services APK found.");
    }

    static /* synthetic */ void a(ii iiVar, ScoinSession scoinSession) {
        is isVar = new is();
        FragmentTransaction fragmentTransactionBeginTransaction = iiVar.getFragmentManager().beginTransaction();
        Bundle bundle = new Bundle();
        bundle.putString("com.vtcmobile.gamesdk.user_name", iiVar.p);
        bundle.putString("com.vtcmobile.gamesdk.user_pw", iiVar.q);
        bundle.putParcelable("com.vtcmobile.gamesdk.user", scoinSession);
        isVar.setArguments(bundle);
        fragmentTransactionBeginTransaction.replace(R.id.container, isVar);
        fragmentTransactionBeginTransaction.addToBackStack(null);
        fragmentTransactionBeginTransaction.commit();
    }

    static /* synthetic */ void a(ii iiVar, Context context, String str) {
        int iC = pp.c(context);
        Log.i(iiVar.h, "Saving regId on app version " + iC);
        iiVar.c.b(iC);
        iiVar.c.h(str);
    }
}