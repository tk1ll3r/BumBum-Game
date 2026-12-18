package defpackage;

import android.app.Activity;
import android.os.Bundle;
import android.support.v4.app.FragmentTransaction;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;

/* JADX INFO: loaded from: classes.dex */
public final class le extends dq implements View.OnClickListener {
    private ScoinButton i;
    private ImageButton j;
    private ImageButton k;
    private ScoinEditText l;
    private ps m;
    private pt n;
    private Bundle o;
    private String p;

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_update_phone, viewGroup, false);
        this.l = (ScoinEditText) this.a.findViewById(R.id.edt_phone);
        this.i = (ScoinButton) this.a.findViewById(R.id.btn_continue);
        this.j = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.k = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.k.setVisibility(4);
        this.i.setOnClickListener(this);
        this.j.setOnClickListener(this);
        this.o = getArguments();
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("UPDATE_PHONE_NUMBER");
    }

    @Override // defpackage.dq
    protected final void b() {
        this.m = new ps();
        this.n = new pt(this.l);
        this.n.a(new pz(getActivity()));
        this.m.a(this.n);
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_continue) {
            if (this.m.a()) {
                this.p = this.l.getText().toString().trim();
                if (this.p.startsWith("0") || this.p.startsWith("+84") || this.p.startsWith("84")) {
                    a("", true);
                    this.e.c(this.h, this.c.k(), this.l.getText().toString(), new lf(this), new lg(this));
                    return;
                }
                if (this.f != null && !((Activity) this.b).isFinishing() && this.f.isShowing()) {
                    this.f.dismiss();
                }
                if (getFragmentManager().findFragmentByTag("update_phone_foreigner") == null) {
                    kx kxVar = new kx();
                    FragmentTransaction fragmentTransactionBeginTransaction = getFragmentManager().beginTransaction();
                    this.o.putString("com.vtcmobile.gamesdk.user_phone", this.l.getText().toString());
                    kxVar.setArguments(this.o);
                    fragmentTransactionBeginTransaction.replace(R.id.container, kxVar, "update_phone_foreigner");
                    fragmentTransactionBeginTransaction.addToBackStack(null);
                    fragmentTransactionBeginTransaction.commit();
                    return;
                }
                return;
            }
            return;
        }
        if (id == R.id.btn_back) {
            getActivity().finish();
        } else if (id == R.id.btn_close) {
            getActivity().finish();
        }
    }
}