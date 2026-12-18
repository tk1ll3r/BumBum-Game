package defpackage;

import android.content.Intent;
import android.os.Bundle;
import android.os.CountDownTimer;
import android.support.v4.content.LocalBroadcastManager;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import android.widget.Toast;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.common.ScoinAction;
import com.vtcmobile.gamesdk.models.ScoinSession;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;

/* JADX INFO: loaded from: classes.dex */
public final class cn extends dq implements View.OnClickListener {
    private ScoinButton i;
    private ImageButton j;
    private ImageButton k;
    private ScoinEditText l;
    private ScoinButton m;
    private String n;
    private ps o;
    private ScoinSession p;
    private pt q;
    private Bundle r;
    private CountDownTimer s;
    private String t;

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_add_phone_foreigner, viewGroup, false);
        this.l = (ScoinEditText) this.a.findViewById(R.id.edt_otp);
        if (getArguments() != null) {
            this.r = getArguments();
            if (this.r.containsKey("com.vtcmobile.gamesdk.user_phone")) {
                this.n = getArguments().getString("com.vtcmobile.gamesdk.user_phone");
            }
            if (oq.LOGIN == null && this.r.containsKey("com.vtcmobile.gamesdk.user")) {
                this.p = (ScoinSession) this.r.getParcelable("com.vtcmobile.gamesdk.user");
            }
        }
        this.i = (ScoinButton) this.a.findViewById(R.id.btn_update);
        this.m = (ScoinButton) this.a.findViewById(R.id.btn_recall);
        this.j = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.k = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.k.setVisibility(4);
        this.i.setOnClickListener(this);
        this.j.setOnClickListener(this);
        this.m.setOnClickListener(this);
        if (TextUtils.isEmpty(this.n)) {
            Toast.makeText(this.b, "Có lỗi xảy ra. Vui lòng thử lại", 0).show();
            getFragmentManager().popBackStack();
        } else {
            a(this.n);
        }
        this.s = new co(this, 120000L, 1000L);
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("ADD_PHONE_NUMBER_FOREIGNER");
    }

    @Override // defpackage.dq
    protected final void b() {
        this.o = new ps();
        this.q = new pt(this.l);
        this.q = new pt(this.l);
        this.q.a(new py(getActivity()));
        this.o.a(this.q);
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_update) {
            if (this.o.a()) {
                a("", true);
                if (!TextUtils.isEmpty(this.n) && !TextUtils.isEmpty(this.t)) {
                    this.e.b(this.h, this.c.k(), this.n, this.t, this.l.getText().toString(), new cp(this), new cr(this));
                    return;
                }
                return;
            }
            return;
        }
        if (id == R.id.btn_back) {
            getFragmentManager().popBackStack();
            return;
        }
        if (id == R.id.btn_close) {
            if (oq.LOGIN == null) {
                Intent intent = new Intent(ScoinAction.LOGIN_SUCCESS_ACTION);
                Bundle bundle = new Bundle();
                bundle.putParcelable("com.vtcmobile.gamesdk.user", this.p);
                intent.putExtras(bundle);
                LocalBroadcastManager.getInstance(this.b).sendBroadcast(intent);
                getActivity().finish();
                return;
            }
            getActivity().finish();
            return;
        }
        if (id == R.id.btn_recall && !TextUtils.isEmpty(this.n)) {
            this.m.setEnabled(false);
            a(this.n);
        }
    }

    private void a(String str) {
        if (!TextUtils.isEmpty(str)) {
            this.e.k(this.h, str, new cs(this), new ct(this));
        }
    }
}