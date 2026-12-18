package defpackage;

import android.content.Intent;
import android.os.Bundle;
import android.support.v4.content.LocalBroadcastManager;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.ScoinSession;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;

/* JADX INFO: loaded from: classes.dex */
public final class is extends dq implements View.OnClickListener {
    private ScoinButton i;
    private ImageButton j;
    private ImageButton k;
    private ScoinSession l;
    private ScoinEditText m;
    private ScoinEditText n;
    private Bundle o;
    private String p;
    private String q;

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        this.l = (ScoinSession) getArguments().getParcelable("com.vtcmobile.gamesdk.user");
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_register_success, viewGroup, false);
        if (getArguments() != null) {
            this.o = getArguments();
            if (this.o.containsKey("com.vtcmobile.gamesdk.user_name")) {
                this.p = this.o.getString("com.vtcmobile.gamesdk.user_name");
            }
            if (this.o.containsKey("com.vtcmobile.gamesdk.user_pw")) {
                this.q = this.o.getString("com.vtcmobile.gamesdk.user_pw");
            }
        }
        this.m = (ScoinEditText) this.a.findViewById(R.id.edt_username);
        this.m.setText(this.p);
        this.n = (ScoinEditText) this.a.findViewById(R.id.edt_password);
        this.n.setText(this.q);
        this.i = (ScoinButton) this.a.findViewById(R.id.btn_finish);
        this.j = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.k = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.k.setVisibility(4);
        this.i.setOnClickListener(this);
        this.j.setOnClickListener(this);
        this.k.setOnClickListener(this);
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
    }

    @Override // defpackage.dq
    protected final void b() {
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_finish) {
            int i = ov.a;
            Intent intent = new Intent("com.scoin.login.success");
            Bundle bundle = new Bundle();
            bundle.putParcelable("com.vtcmobile.gamesdk.user", this.l);
            intent.putExtras(bundle);
            LocalBroadcastManager.getInstance(this.b).sendBroadcast(intent);
            getActivity().finish();
            return;
        }
        if (id == R.id.btn_back) {
            getFragmentManager().popBackStack();
        }
    }
}