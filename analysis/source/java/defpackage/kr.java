package defpackage;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;

/* JADX INFO: loaded from: classes.dex */
public final class kr extends dq implements View.OnClickListener {
    private ScoinButton i;
    private ImageButton j;
    private ImageButton k;
    private ScoinEditText l;
    private ScoinEditText m;
    private ScoinEditText n;
    private ps o;

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_update_pw, viewGroup, false);
        this.i = (ScoinButton) this.a.findViewById(R.id.btn_complete);
        this.j = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.k = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.k.setVisibility(4);
        this.l = (ScoinEditText) this.a.findViewById(R.id.edt_old_password);
        this.m = (ScoinEditText) this.a.findViewById(R.id.edt_new_password);
        this.n = (ScoinEditText) this.a.findViewById(R.id.edt_confirm_password);
        this.i.setOnClickListener(this);
        this.j.setOnClickListener(this);
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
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
        pt ptVar = new pt(this.l);
        ptVar.a(new py(this.b));
        pt ptVar2 = new pt(this.m);
        ptVar2.a(new py(this.b));
        pv pvVar = new pv(this.m, this.n);
        qa qaVar = new qa(this.b, R.string.validator_string_length);
        qaVar.b("^.{6,16}$");
        ptVar2.a(qaVar);
        ptVar2.a(new qb(this.b));
        this.o.a(ptVar2);
        this.o.a(ptVar);
        this.o.a(pvVar);
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_complete) {
            if (this.o.a()) {
                a("", true);
                this.e.a(this.h, this.c.k(), this.l.getText().toString().trim(), this.m.getText().toString().trim(), new ks(this), new ku(this));
                return;
            }
            return;
        }
        if (id == R.id.btn_back) {
            getActivity().finish();
        }
    }

    static /* synthetic */ Response.Listener b(kr krVar) {
        return new kv(krVar);
    }

    static /* synthetic */ Response.ErrorListener c(kr krVar) {
        return new kw(krVar);
    }
}