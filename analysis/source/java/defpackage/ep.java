package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class ep implements Response.Listener {
    private /* synthetic */ ej a;

    ep(ej ejVar) {
        this.a = ejVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (!z || i != 0) {
                ms.a("GET_USERINFO", "ERROR", jSONObject.getString("message"));
                return;
            }
            ok okVarA = ok.a(jSONObject);
            if (okVarA != null) {
                if (!TextUtils.isEmpty(okVarA.b)) {
                    this.a.c.i(okVarA.b);
                }
                if (!TextUtils.isEmpty(okVarA.c)) {
                    this.a.r.setText("Số điện thoại liên lạc: " + pp.f(okVarA.c));
                    this.a.c.j(okVarA.c);
                }
            }
            ms.a("GET_USERINFO", "SUCCESS", "");
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}