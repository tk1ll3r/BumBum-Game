package defpackage;

import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.CountDownTimer;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import android.widget.Toast;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;

/* JADX INFO: loaded from: classes.dex */
public final class it extends dq implements View.OnClickListener {
    private ScoinEditText i;
    private ScoinButton j;
    private ScoinButton k;
    private ImageButton l;
    private ImageButton m;
    private ScoinTextView n;
    private ps o;
    private nj r;
    private ok t;
    private Bundle u;
    private CountDownTimer v;
    private String w;
    private String p = "";
    private String q = "";
    private String s = "";

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_remove_acc_by_phone_foreigner, viewGroup, false);
        this.i = (ScoinEditText) this.a.findViewById(R.id.edt_otp);
        this.j = (ScoinButton) this.a.findViewById(R.id.btn_recall);
        this.k = (ScoinButton) this.a.findViewById(R.id.btn_complete);
        this.l = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.m = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.m.setVisibility(4);
        this.n = (ScoinTextView) this.a.findViewById(R.id.tv_header);
        this.n.setText("Tài khoản kết nối");
        this.j.setOnClickListener(this);
        this.l.setOnClickListener(this);
        this.k.setOnClickListener(this);
        if (getArguments() != null) {
            this.u = getArguments();
            if (this.u.containsKey("com.vtcmobile.openid.acc.type")) {
                this.r = (nj) getArguments().get("com.vtcmobile.openid.acc.type");
                if (this.r == nj.FACEBOOK) {
                    this.s = "facebook";
                } else if (this.r == nj.GOOGLE) {
                    this.s = "google";
                }
            }
            if (this.u.containsKey("com.vtcmobile.gamesdk.user")) {
                this.t = (ok) getArguments().get("com.vtcmobile.gamesdk.user");
                if (this.t != null) {
                    this.q = this.t.c;
                    this.p = this.c.e();
                }
            }
        }
        if (TextUtils.isEmpty(this.q)) {
            Toast.makeText(this.b, "Có lỗi xảy ra. Vui lòng thử lại", 0).show();
            getFragmentManager().popBackStack();
        } else {
            a(this.q);
        }
        this.v = new iu(this, 120000L, 1000L);
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("REMOVE_OPENID_BY_PHONE");
    }

    @Override // defpackage.dq
    protected final void b() {
        this.o = new ps();
        pt ptVar = new pt(this.i);
        ptVar.a(new py(this.b));
        this.o.a(ptVar);
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_back) {
            getFragmentManager().popBackStack();
            return;
        }
        if (id == R.id.btn_complete) {
            if (this.o.a()) {
                a("", true);
                this.e.f(this.h, this.c.k(), this.i.getText().toString(), this.s, this.w, new iv(this), new ix(this));
                return;
            }
            return;
        }
        if (id == R.id.btn_sms_right) {
            if (!TextUtils.isEmpty(this.p)) {
                try {
                    Intent intent = new Intent("android.intent.action.SENDTO", Uri.parse("smsto:8030"));
                    intent.putExtra("sms_body", "MID DT " + this.p);
                    startActivity(intent);
                    return;
                } catch (Exception e) {
                    return;
                }
            }
            getFragmentManager().popBackStack();
            return;
        }
        if (id == R.id.btn_recall && !TextUtils.isEmpty(this.q)) {
            this.j.setEnabled(false);
            a(this.q);
        }
    }

    private void a(String str) {
        if (!TextUtils.isEmpty(str)) {
            this.e.k(this.h, str, new iy(this), new iz(this));
        }
    }
}