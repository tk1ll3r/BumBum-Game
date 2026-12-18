package defpackage;

import android.os.Bundle;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;

/* JADX INFO: loaded from: classes.dex */
public final class kn extends dq implements View.OnClickListener {
    private ScoinButton i;
    private ImageButton j;
    private ImageButton k;
    private ScoinEditText l;
    private ScoinEditText m;
    private ScoinEditText n;
    private ScoinEditText o;
    private ScoinTextView p;
    private ps q;

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_update_id, viewGroup, false);
        this.i = (ScoinButton) this.a.findViewById(R.id.btn_complete);
        this.j = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.k = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.k.setVisibility(4);
        this.l = (ScoinEditText) this.a.findViewById(R.id.edt_new_id);
        this.m = (ScoinEditText) this.a.findViewById(R.id.edt_current_id);
        this.n = (ScoinEditText) this.a.findViewById(R.id.edt_phone);
        this.o = (ScoinEditText) this.a.findViewById(R.id.edt_connected_email);
        this.p = (ScoinTextView) this.a.findViewById(R.id.note3);
        this.i.setOnClickListener(this);
        this.j.setOnClickListener(this);
        if (this.c != null) {
            String strP = this.c.p();
            String strQ = this.c.q();
            if (!TextUtils.isEmpty(strP) && !TextUtils.isEmpty(strQ)) {
                if (TextUtils.equals(strP, strQ)) {
                    this.p.setText("Gợi ý: Bạn vui lòng nhập email " + strQ);
                } else {
                    this.p.setText("Gợi ý: Bạn vui lòng nhập một trong những email sau: " + strQ + " ," + strP);
                }
            } else {
                if (!TextUtils.isEmpty(strQ)) {
                    this.p.setText("Gợi ý: Bạn vui lòng nhập email " + strQ);
                }
                if (!TextUtils.isEmpty(strP)) {
                    this.p.setText("Gợi ý: Bạn vui lòng nhập email " + strP);
                }
            }
        }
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
        this.q = new ps();
        pt ptVar = new pt(this.l);
        ptVar.a(new py(this.b));
        ptVar.a(new px(this.b));
        qa qaVar = new qa(this.b, R.string.validator_id_passport_lenght);
        qaVar.b("^[\\d*[A-Z]?\\d*]{7,13}$");
        ptVar.a(qaVar);
        pt ptVar2 = new pt(this.m);
        ptVar2.a(new py(this.b));
        pt ptVar3 = new pt(this.n);
        ptVar3.a(new py(this.b));
        pt ptVar4 = new pt(this.o);
        ptVar4.a(new py(this.b));
        this.q.a(ptVar3);
        this.q.a(ptVar);
        this.q.a(ptVar2);
        this.q.a(ptVar4);
        ms.a("UPDATE_ID_PASSPORT");
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_complete) {
            if (this.q.a()) {
                a("", true);
                this.e.b(this.h, this.c.k(), this.l.getText().toString().trim(), this.m.getText().toString().trim(), this.o.getText().toString(), this.n.getText().toString(), new ko(this), new kq(this));
                return;
            }
            return;
        }
        if (id == R.id.btn_back) {
            getActivity().finish();
        }
    }
}