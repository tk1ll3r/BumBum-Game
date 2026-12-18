package defpackage;

import android.content.Context;
import android.content.Intent;
import android.graphics.drawable.Drawable;
import android.os.Bundle;
import android.text.TextUtils;
import android.widget.Toast;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.R;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class mg implements Response.Listener {
    private /* synthetic */ ll a;

    mg(ll llVar) {
        this.a = llVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (this.a.f != null && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (!z || i != 0) {
                if (i != -2) {
                    ms.a("GET_USERINFO", "ERROR", jSONObject.getString("message"));
                    Context context = this.a.b;
                    Toast.makeText(context, String.format(context.getString(R.string.error_message), Integer.valueOf(i)), 1).show();
                    return;
                }
                try {
                    al alVarA = al.a(new JSONObject(pp.a(this.a.b.getPackageName(), "config.sdk")));
                    Intent intent = new Intent(this.a.b, (Class<?>) AuthenActivity.class);
                    Bundle bundle = new Bundle();
                    bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) alVarA.b);
                    intent.putExtras(bundle);
                    this.a.b.startActivity(intent);
                    return;
                } catch (Exception e) {
                    e.printStackTrace();
                    return;
                }
            }
            ms.a("GET_USERINFO", "SUCCESS", "");
            this.a.F = ok.a(jSONObject);
            if (this.a.F != null) {
                if (!TextUtils.isEmpty(this.a.F.d)) {
                    this.a.i.setText(pp.f(this.a.F.d));
                    this.a.i.setActionIconId(R.drawable.ic_pencil);
                }
                if (!TextUtils.isEmpty(this.a.F.c)) {
                    this.a.k.setText(pp.f(this.a.F.c));
                    this.a.k.setActionIconId(R.drawable.ic_pencil);
                    this.a.c.j(this.a.F.c);
                }
                if (TextUtils.isEmpty(this.a.F.e)) {
                    this.a.m.setText("");
                    this.a.m.setActionIconId(R.drawable.ic_next);
                } else {
                    this.a.m.setText(this.a.F.e);
                    this.a.c.k(this.a.F.e);
                    this.a.m.setActionIconId(R.drawable.ic_close_x);
                }
                if (TextUtils.isEmpty(this.a.F.f)) {
                    this.a.n.setText("");
                    this.a.n.setActionIconId(R.drawable.ic_next);
                } else {
                    this.a.n.setText(this.a.F.f);
                    this.a.c.k(this.a.F.f);
                    this.a.n.setActionIconId(R.drawable.ic_close_x);
                }
                this.a.j.setText("abcdkfljksaldf");
                this.a.j.setActionIconId(R.drawable.ic_pencil);
                if (!TextUtils.isEmpty(this.a.F.a)) {
                    this.a.o.setText(this.a.F.a);
                }
                if (this.a.F.i.booleanValue()) {
                    if (this.a.b == null || !this.a.isAdded()) {
                        return;
                    }
                    Drawable[] compoundDrawables = this.a.l.getCompoundDrawables();
                    this.a.l.setCompoundDrawablesWithIntrinsicBounds(this.a.getResources().getDrawable(R.drawable.ic_lock_normal), compoundDrawables[1], compoundDrawables[2], compoundDrawables[3]);
                    return;
                }
                if (this.a.b == null || !this.a.isAdded()) {
                    return;
                }
                Drawable[] compoundDrawables2 = this.a.l.getCompoundDrawables();
                this.a.l.setCompoundDrawablesWithIntrinsicBounds(this.a.getResources().getDrawable(R.drawable.ic_lock_open_normal), compoundDrawables2[1], compoundDrawables2[2], compoundDrawables2[3]);
            }
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}