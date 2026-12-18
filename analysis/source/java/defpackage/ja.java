package defpackage;

import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.text.SpannableString;
import android.text.TextUtils;
import android.text.style.ForegroundColorSpan;
import android.text.style.StyleSpan;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;

/* JADX INFO: loaded from: classes.dex */
public final class ja extends dq implements View.OnClickListener {
    private ScoinEditText i;
    private ScoinButton j;
    private ScoinButton k;
    private ImageButton l;
    private ImageButton m;
    private ScoinTextView n;
    private ScoinTextView o;
    private ScoinTextView p;
    private ps q;
    private nj t;
    private ok v;
    private Bundle w;
    private String r = "";
    private String s = "";
    private String u = "";

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_remove_acc_by_phone_native, viewGroup, false);
        this.i = (ScoinEditText) this.a.findViewById(R.id.edt_otp);
        this.n = (ScoinTextView) this.a.findViewById(R.id.tv_note1);
        this.o = (ScoinTextView) this.a.findViewById(R.id.btn_sms_left);
        this.j = (ScoinButton) this.a.findViewById(R.id.btn_sms_right);
        this.k = (ScoinButton) this.a.findViewById(R.id.btn_complete);
        this.l = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.m = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.m.setVisibility(4);
        this.p = (ScoinTextView) this.a.findViewById(R.id.tv_header);
        this.p.setText("Tài khoản kết nối");
        this.j.setOnClickListener(this);
        this.l.setOnClickListener(this);
        this.k.setOnClickListener(this);
        if (getArguments() != null) {
            this.w = getArguments();
            if (this.w != null) {
                if (this.w.containsKey("com.vtcmobile.openid.acc.type")) {
                    this.t = (nj) this.w.get("com.vtcmobile.openid.acc.type");
                    if (this.t == nj.FACEBOOK) {
                        this.u = "facebook";
                    } else if (this.t == nj.GOOGLE) {
                        this.u = "google";
                    }
                }
                if (this.w.containsKey("com.vtcmobile.gamesdk.user")) {
                    this.v = (ok) this.w.get("com.vtcmobile.gamesdk.user");
                    if (this.v != null) {
                        this.s = this.v.c;
                    }
                }
                if (this.w.containsKey("com.vtcmobile.gamesdk.user.name.temp")) {
                    this.r = (String) this.w.get("com.vtcmobile.gamesdk.user.name.temp");
                } else {
                    this.r = this.v.a;
                }
            }
        }
        String str = String.format(this.b.getResources().getString(R.string.lbl_sms_syntax_remove_acc), pp.f(this.s), this.r);
        SpannableString spannableString = new SpannableString(str);
        spannableString.setSpan(new ForegroundColorSpan(-11550231), this.s.length() + 48, this.s.length() + 55 + this.r.length(), 33);
        spannableString.setSpan(new StyleSpan(1), this.s.length() + 48, this.s.length() + 55 + this.r.length(), 33);
        spannableString.setSpan(new ForegroundColorSpan(-11550231), this.s.length() + 60 + this.r.length(), str.length(), 33);
        spannableString.setSpan(new StyleSpan(1), this.s.length() + 60 + this.r.length(), str.length(), 33);
        this.n.setText(spannableString);
        String str2 = String.format(this.b.getResources().getString(R.string.sms_syntax_remove_acc), this.r);
        SpannableString spannableString2 = new SpannableString(str2);
        spannableString2.setSpan(new ForegroundColorSpan(-11550231), 0, this.r.length() + 7, 33);
        spannableString2.setSpan(new StyleSpan(1), 0, this.r.length() + 7, 33);
        spannableString2.setSpan(new ForegroundColorSpan(-11550231), this.r.length() + 11, str2.length(), 33);
        spannableString2.setSpan(new StyleSpan(1), this.r.length() + 11, str2.length(), 33);
        this.o.setText(spannableString2);
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("REMOVE_OPENID_BY_PHONE");
    }

    @Override // defpackage.dq
    protected final void b() {
        this.q = new ps();
        pt ptVar = new pt(this.i);
        ptVar.a(new py(this.b));
        this.q.a(ptVar);
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_back) {
            getFragmentManager().popBackStack();
            return;
        }
        if (id == R.id.btn_complete) {
            if (this.q.a()) {
                a("", true);
                this.e.d(this.h, this.c.k(), this.i.getText().toString(), this.u, new jb(this), new jd(this));
                return;
            }
            return;
        }
        if (id == R.id.btn_sms_right) {
            if (!TextUtils.isEmpty(this.r)) {
                try {
                    Intent intent = new Intent("android.intent.action.SENDTO", Uri.parse("smsto:8030"));
                    intent.putExtra("sms_body", "MID DT " + this.r);
                    startActivity(intent);
                    return;
                } catch (Exception e) {
                    return;
                }
            }
            getFragmentManager().popBackStack();
        }
    }
}