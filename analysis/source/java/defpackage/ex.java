package defpackage;

import android.os.Bundle;
import android.os.CountDownTimer;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;

/* JADX INFO: loaded from: classes.dex */
public final class ex extends dq implements View.OnClickListener {
    private ScoinEditText i;
    private ScoinEditText j;
    private ScoinEditText k;
    private ScoinButton l;
    private ScoinButton m;
    private ImageButton n;
    private ImageButton o;
    private ps p;
    private String q = "";
    private String r = "";
    private CountDownTimer s;
    private Bundle t;
    private String u;

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_forgot_pw_foreigner, viewGroup, false);
        this.j = (ScoinEditText) this.a.findViewById(R.id.edt_confirm_password);
        this.i = (ScoinEditText) this.a.findViewById(R.id.edt_new_password);
        this.k = (ScoinEditText) this.a.findViewById(R.id.edt_otp);
        this.m = (ScoinButton) this.a.findViewById(R.id.btn_forgot_pw);
        this.l = (ScoinButton) this.a.findViewById(R.id.btn_recall);
        this.n = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.o = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.o.setVisibility(4);
        this.n.setOnClickListener(this);
        this.m.setOnClickListener(this);
        this.l.setOnClickListener(this);
        if (getArguments() != null) {
            this.t = getArguments();
            if (this.t.containsKey("com.vtcmobile.gamesdk.user_phone")) {
                this.r = getArguments().getString("com.vtcmobile.gamesdk.user_phone");
            }
            if (this.t.containsKey("com.vtcmobile.gamesdk.user_name")) {
                this.q = getArguments().getString("com.vtcmobile.gamesdk.user_name");
            }
        }
        this.s = new ey(this, 120000L, 1000L);
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("FORGOT_PW_FOREIGNER");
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
        this.p = new ps();
        pt ptVar = new pt(this.i);
        ptVar.a(new py(this.b));
        pv pvVar = new pv(this.i, this.j);
        qa qaVar = new qa(this.b, R.string.validator_string_length);
        qaVar.b("^.{6,16}$");
        ptVar.a(qaVar);
        ptVar.a(new qb(this.b));
        pt ptVar2 = new pt(this.k);
        ptVar2.a(new py(this.b));
        this.p.a(ptVar);
        this.p.a(ptVar2);
        this.p.a(pvVar);
        c();
    }

    private void c() {
        if (!TextUtils.isEmpty(this.r)) {
            this.e.k(this.h, this.r, new fc(this), new fd(this));
        }
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id != R.id.btn_back) {
            if (id == R.id.btn_forgot_pw) {
                if (this.p.a()) {
                    a("", true);
                    if (!TextUtils.isEmpty(this.q) && !TextUtils.isEmpty(this.u)) {
                        this.e.e(this.h, this.q, this.i.getText().toString(), this.k.getText().toString(), this.u, new ez(this), new fb(this));
                        return;
                    }
                    return;
                }
                return;
            }
            if (id == R.id.btn_recall) {
                if (!TextUtils.isEmpty(this.q)) {
                    c();
                    return;
                }
            } else {
                return;
            }
        }
        getFragmentManager().popBackStack();
    }
}