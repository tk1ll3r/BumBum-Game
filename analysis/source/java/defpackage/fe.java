package defpackage;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;

/* JADX INFO: loaded from: classes.dex */
public final class fe extends dq implements View.OnClickListener {
    private ImageButton i;
    private ImageButton j;
    private ScoinButton k;
    private ScoinEditText l;
    private ps m;

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_forgot_pw, viewGroup, false);
        this.k = (ScoinButton) this.a.findViewById(R.id.btn_next);
        this.i = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.j = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.j.setVisibility(4);
        this.l = (ScoinEditText) this.a.findViewById(R.id.edt_username);
        this.k.setOnClickListener(this);
        this.i.setOnClickListener(this);
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("FORGOT_PW");
    }

    @Override // defpackage.dq
    protected final void b() {
        this.m = new ps();
        pt ptVar = new pt(this.l);
        ptVar.a(new py(this.b));
        this.m.a(ptVar);
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_back) {
            getFragmentManager().popBackStack();
        } else if (id == R.id.btn_next && this.m.a()) {
            a("", true);
            this.e.j(this.h, this.l.getText().toString(), new ff(this), new fg(this));
        }
    }
}