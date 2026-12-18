package defpackage;

import android.annotation.SuppressLint;
import android.content.Intent;
import android.graphics.Bitmap;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.support.v7.widget.DefaultItemAnimator;
import android.support.v7.widget.LinearLayoutManager;
import android.support.v7.widget.RecyclerView;
import android.util.Base64;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import android.widget.Spinner;
import android.widget.SpinnerAdapter;
import android.widget.Toast;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.widgets.ScoinButton;
import com.vtcmobile.gamesdk.widgets.ScoinEditText;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public final class ef extends dq implements View.OnClickListener {
    private static int v = 101;
    private static int w = 102;
    private LinearLayoutManager B;
    private ScoinEditText i;
    private ScoinEditText j;
    private ScoinButton k;
    private ScoinButton l;
    private Spinner m;
    private ImageButton n;
    private RecyclerView o;
    private ImageButton p;
    private ps q;
    private j t;
    private Uri y;
    private q z;
    private String r = "";
    private String s = "";
    private List u = new ArrayList();
    private String x = "";
    private List A = new ArrayList();
    private final String C = getClass().getSimpleName();

    @Override // defpackage.dq, android.support.v4.app.Fragment
    public final View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.a = layoutInflater.inflate(R.layout.fragment_compose_support, viewGroup, false);
        this.i = (ScoinEditText) this.a.findViewById(R.id.edt_issue_title);
        this.j = (ScoinEditText) this.a.findViewById(R.id.edt_issue_content);
        this.m = (Spinner) this.a.findViewById(R.id.spn_issue_type);
        this.o = (RecyclerView) this.a.findViewById(R.id.recycler_view);
        this.B = new LinearLayoutManager(this.b);
        this.B.setOrientation(0);
        this.k = (ScoinButton) this.a.findViewById(R.id.btn_submit);
        this.l = (ScoinButton) this.a.findViewById(R.id.btn_cancel);
        this.n = (ImageButton) this.a.findViewById(R.id.btn_add_image);
        this.p = (ImageButton) this.a.findViewById(R.id.btn_back);
        this.k.setOnClickListener(this);
        this.l.setOnClickListener(this);
        this.n.setOnClickListener(this);
        this.p.setOnClickListener(this);
        this.u.add(new ng("GAME", "Báo lỗi game"));
        this.u.add(new ng("PAYMENTCARD", "Nạp thẻ cào điện thoại"));
        this.u.add(new ng("PAYMENTSMS", "Thanh toán SMS"));
        this.u.add(new ng("PAYMENTBANK", "Thanh toán ngân hàng"));
        this.u.add(new ng("PAYMENTSCOIN", "Thanh toán Scoin"));
        this.u.add(new ng("PAYMENTGOOGLEPLAY", "Thanh toán Google Play"));
        this.u.add(new ng("ACCOUNT", "Khóa - Mở khóa tài khoản"));
        this.t = new j(this.b, R.layout.card_item, this.u);
        this.t.setDropDownViewResource(R.layout.simple_spinner_dropdown_item);
        this.m.setAdapter((SpinnerAdapter) this.t);
        this.m.setSelection(this.u.size());
        return this.a;
    }

    @Override // defpackage.dq
    protected final void a() {
        ms.a("COMPOSE_ISSUE");
    }

    @Override // defpackage.dq
    protected final void b() {
        this.q = new ps();
        pt ptVar = new pt(this.i);
        ptVar.a(new py(this.b));
        pt ptVar2 = new pt(this.j);
        ptVar2.a(new py(this.b));
        this.q.a(ptVar);
        this.q.a(ptVar2);
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        int id = view.getId();
        if (id == R.id.btn_submit) {
            if (this.q.a()) {
                ms.a("SUBMIT_ISSUE", "START", "");
                a("", true);
                try {
                    if (this.y != null) {
                        this.x = Base64.encodeToString(pp.a(this.b, this.y, 512, 512), 2);
                    }
                } catch (IOException e) {
                    e.printStackTrace();
                }
                this.e.a(this.C, ((ng) this.m.getSelectedItem()).a, this.r, this.s, this.c.d(), this.i.getText().toString().trim(), this.j.getText().toString().trim(), this.x, "1", new eg(this), new eh(this));
                return;
            }
            return;
        }
        if (id != R.id.btn_add_image) {
            if (id == R.id.btn_back) {
                getActivity().finish();
                return;
            } else if (id == R.id.btn_close) {
                getActivity().finish();
                return;
            } else {
                if (id == R.id.btn_cancel) {
                    getActivity().finish();
                    return;
                }
                return;
            }
        }
        if (Build.VERSION.SDK_INT < 19) {
            Intent intent = new Intent();
            intent.setType("image/*");
            intent.setAction("android.intent.action.GET_CONTENT");
            getActivity().startActivityForResult(Intent.createChooser(intent, "Select Source"), v);
            return;
        }
        Intent intent2 = new Intent("android.intent.action.OPEN_DOCUMENT");
        intent2.addCategory("android.intent.category.OPENABLE");
        intent2.setType("image/*");
        getActivity().startActivityForResult(intent2, w);
    }

    @Override // android.support.v4.app.Fragment
    @SuppressLint({"NewApi"})
    public final void onActivityResult(int i, int i2, Intent intent) {
        if (i2 == -1 && intent != null) {
            if (i == v) {
                this.y = intent.getData();
                return;
            }
            if (i == w) {
                this.y = intent.getData();
                this.b.getContentResolver().takePersistableUriPermission(this.y, intent.getFlags() & 3);
                try {
                    Bitmap bitmapB = pp.b(this.b, this.y, 100, 100);
                    if (bitmapB != null) {
                        this.A.clear();
                        this.A.add(bitmapB);
                        this.n.setVisibility(4);
                        this.z = new q(this.A, this.b, new ei(this));
                        this.o.setAdapter(this.z);
                        this.o.setHasFixedSize(true);
                        this.o.setVisibility(0);
                        this.o.setLayoutManager(this.B);
                        this.o.setItemAnimator(new DefaultItemAnimator());
                    } else {
                        Toast.makeText(this.b, "Có lỗi xảy ra. Vui lòng thử lại sau !", 1).show();
                    }
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }
    }
}