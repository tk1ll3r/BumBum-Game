package defpackage;

import com.android.volley.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class iq implements Response.Listener {
    private /* synthetic */ ii a;

    iq(ii iiVar) {
        this.a = iiVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        try {
            if (jSONObject.getInt("error_code") == 0) {
                ms.a("REGISTER_GCM", "SUCCESS", "");
            } else {
                ms.a("REGISTER_GCM", "ERROR", "");
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}