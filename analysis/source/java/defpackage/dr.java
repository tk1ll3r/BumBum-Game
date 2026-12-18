package defpackage;

import android.os.Bundle;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;
import android.widget.Spinner;
import com.android.volley.Response;
import com.android.volley.toolbox.NetworkImageView;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class dr extends dq implements View.OnClickListener {
    private List A;
    private ScoinEditText i;
    private ScoinEditText j;
    private ScoinTextView k;
    private ScoinTextView l;
    private ScoinButton m;
    private ImageButton n;
    private ImageButton o;
    private Spinner p;
    private List q;
    private e r;
    private LinearLayout s;
    private LinearLayout t;
    private RelativeLayout u;
    private ps v;
    private nw w;
    private LayoutInflater x;
    private String y;
    private Bundle z;

    public dr() {
        new ArrayList();
        this.y = "";
        this.A = new ArrayList();
    }

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_card_payment, viewGroup, false);
        this.i = (ScoinEditText) this.a.findViewById(R.id.edt_card_code);
        this.j = (ScoinEditText) this.a.findViewById(R.id.edt_card_serial);
        this.p = (Spinner) this.a.findViewById(R.id.spn_card);
        this.m = (ScoinButton) this.a.findViewById(R.id.btn_pay);
        this.n = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.o = (ImageButton) this.a.findViewById(R.id.btn_close);
        this.s = (LinearLayout) this.a.findViewById(R.id.card_info_container);
        this.k = (ScoinTextView) this.a.findViewById(R.id.btn_show_details);
        this.l = (ScoinTextView) this.a.findViewById(R.id.tv_notice);
        this.t = (LinearLayout) this.a.findViewById(R.id.policy_info_container);
        this.u = (RelativeLayout) this.a.findViewById(R.id.rl_show_details);
        this.p.setOnItemSelectedListener(new ds(this));
        this.m.setOnClickListener(this);
        this.k.setOnClickListener(this);
        this.k.setActionIconId(R.drawable.ic_arrow_close_blue);
        this.k.setListener(new dv(this));
        this.n.setOnClickListener(this);
        this.o.setOnClickListener(this);
        this.x = layoutInflater;
        return this.a;
    }

    @Override // defpackage.dq
    protected final void b() {
        this.v = new ps();
        pt ptVar = new pt(this.i);
        ptVar.a(new py(this.b));
        pt ptVar2 = new pt(this.j);
        ptVar2.a(new py(this.b));
        this.v.a(ptVar);
        this.v.a(ptVar2);
        a("", false);
        this.e.d(this.h, this.c.k(), new dx(this), new dy(this));
        if (this.e != null) {
            this.e.m(this.h, "card", new dt(this), new du(this));
        }
        try {
            Bundle arguments = getArguments();
            this.w = (nw) arguments.getParcelable("icon");
            if (arguments.containsKey("com.vtcmobile.gamesdk.payment.notice")) {
                arguments.getString("com.vtcmobile.gamesdk.payment.notice");
            }
            arguments.getParcelableArrayList("com.vtcmobile.gamesdk.payment.card");
        } catch (Exception e) {
        }
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_pay) {
            if (this.v.a()) {
                a("", false);
                this.e.a(this.h, this.c.k(), this.y, String.valueOf(((ns) this.p.getSelectedItem()).a), this.j.getText().toString(), this.i.getText().toString(), new dz(this), new ec(this));
                ms.a("PAYMENT_CARD", "START", "");
                return;
            }
            return;
        }
        if (id == R.id.btn_back) {
            getFragmentManager().popBackStack();
            return;
        }
        if (id == R.id.btn_close) {
            getActivity().finish();
        } else if (id == R.id.btn_show_details) {
            this.s.startAnimation(new qp(this.s, 300, new dw(this)));
        }
    }

    @Override // defpackage.dq
    protected final void a() {
        if (getArguments() != null) {
            this.z = getArguments();
            if (this.z.containsKey("com.vtcmobile.gamesdk.partner.info")) {
                this.y = this.z.getString("com.vtcmobile.gamesdk.partner.info");
            }
        }
        ms.a("PAYMENT_CARD");
    }

    static /* synthetic */ void a(dr drVar, ns nsVar) {
        if (nsVar == null) {
            return;
        }
        drVar.s.removeAllViews();
        drVar.u.setVisibility(0);
        List<ny> list = nsVar.c;
        if (!TextUtils.isEmpty(nsVar.d)) {
            drVar.l.setText(nsVar.d);
            drVar.l.setVisibility(0);
            drVar.s.addView(drVar.l);
        } else {
            drVar.l.setVisibility(8);
        }
        for (ny nyVar : list) {
            View viewInflate = drVar.x.inflate(R.layout.list_card_info_item, (ViewGroup) null);
            viewInflate.setPadding(0, 10, 0, 0);
            ScoinTextView scoinTextView = (ScoinTextView) viewInflate.findViewById(R.id.txt_amount);
            NetworkImageView networkImageView = (NetworkImageView) viewInflate.findViewById(R.id.img_virtual_currency_icon);
            ScoinTextView scoinTextView2 = (ScoinTextView) viewInflate.findViewById(R.id.txt_ingame_amount);
            ScoinTextView scoinTextView3 = (ScoinTextView) viewInflate.findViewById(R.id.tv_promotion);
            ScoinTextView scoinTextView4 = (ScoinTextView) viewInflate.findViewById(R.id.tv_currency);
            scoinTextView.setText(String.format(drVar.getResources().getString(R.string.send_format), pp.a(nyVar.a), "đ"));
            if (TextUtils.equals(drVar.w.a, "STRING")) {
                scoinTextView2.setVisibility(0);
                networkImageView.setVisibility(8);
                scoinTextView2.setText(pp.a(nyVar.b));
                if (nyVar.c > 0.0d) {
                    scoinTextView3.setText(pp.a(nyVar.c));
                    scoinTextView3.setVisibility(0);
                    scoinTextView2.setPaintFlags(scoinTextView3.getPaintFlags() | 16);
                }
                scoinTextView4.setText(drVar.w.b);
            } else {
                scoinTextView2.setVisibility(8);
                networkImageView.setVisibility(0);
                networkImageView.setImageUrl(drVar.w.b, mx.b());
                scoinTextView2.setText("+" + String.valueOf(nyVar.b));
                if (nyVar.c > 0.0d) {
                    scoinTextView3.setText(pp.a(nyVar.c));
                    scoinTextView3.setVisibility(0);
                    scoinTextView2.setPaintFlags(scoinTextView3.getPaintFlags() | 16);
                }
            }
            drVar.s.addView(viewInflate);
        }
    }

    static /* synthetic */ Response.Listener h(dr drVar) {
        return new ed(drVar);
    }

    static /* synthetic */ Response.ErrorListener i(dr drVar) {
        return new ee(drVar);
    }
}