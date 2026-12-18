package defpackage;

import com.android.volley.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class ib implements Response.Listener {
    private /* synthetic */ hh a;

    ib(hh hhVar) {
        this.a = hhVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        try {
            int i = jSONObject.getInt("error_code");
            if (jSONObject.getBoolean("status") && i == 0) {
                ms.a("LOG_FB_EVENT", "SUCCESS", "");
            } else if (i != -2) {
                ms.a("LOG_FB_EVENT", "ERROR", jSONObject.getString("message"));
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}