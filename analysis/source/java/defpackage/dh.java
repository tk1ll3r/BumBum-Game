package defpackage;

import android.app.Activity;
import android.text.TextUtils;
import com.android.volley.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class dh implements Response.Listener {
    private /* synthetic */ db a;

    dh(db dbVar) {
        this.a = dbVar;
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
            if (!z || i != 0) {
                String string = jSONObject.getString("message");
                ms.a("GET_MISSED_CALL", "ERROR", string);
                if (TextUtils.isEmpty(string)) {
                    d.a(this.a.b, "Có lỗi xảy ra. Vui lòng thử lại sau !");
                    return;
                } else {
                    d.a(this.a.b, string);
                    return;
                }
            }
            this.a.m.setEnabled(false);
            ms.a("GET_MISSED_CALL", "SUCCESS", "");
            if (jSONObject.has("data")) {
                JSONObject jSONObject2 = jSONObject.getJSONObject("data");
                if (jSONObject2.has("keymatch")) {
                    this.a.t = jSONObject2.getString("keymatch");
                }
            }
            this.a.s.start();
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}