package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.widget.ListAdapter;
import android.widget.SpinnerAdapter;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.R;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class jt implements Response.Listener {
    private /* synthetic */ js a;

    jt(js jsVar) {
        this.a = jsVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (z && i == 0) {
                ms.a("GET_SMS_SYNTAX", "SUCCESS", "");
                no noVarA = no.a(jSONObject);
                if (noVarA != null) {
                    this.a.m = noVarA.a;
                    this.a.m.add(new nq("Chọn nhà mạng"));
                    this.a.n = new o(this.a.b, R.layout.card_item, this.a.m);
                    this.a.i.setAdapter((SpinnerAdapter) this.a.n);
                    this.a.i.setSelection(this.a.m.size());
                    this.a.p.setAdapter((ListAdapter) this.a.o);
                    return;
                }
                return;
            }
            if (i != -2) {
                String string = jSONObject.getString("message");
                ms.a("GET_SMS_SYNTAX", "ERROR", string);
                d.a(this.a.b, string);
                return;
            }
            try {
                al alVarA = al.a(new JSONObject(pp.a(this.a.b.getPackageName(), "config.sdk")));
                Intent intent = new Intent(this.a.b, (Class<?>) AuthenActivity.class);
                Bundle bundle = new Bundle();
                bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) alVarA.b);
                intent.putExtras(bundle);
                this.a.b.startActivity(intent);
            } catch (Exception e) {
                e.printStackTrace();
            }
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}