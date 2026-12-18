package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class hc implements Response.Listener {
    private /* synthetic */ gs a;

    hc(gs gsVar) {
        this.a = gsVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        try {
            if (jSONObject.has("Link")) {
                this.a.p = jSONObject.getString("Link");
            }
            if (jSONObject.has("Status") && jSONObject.has("ErrorCode") && jSONObject.has("Data")) {
                JSONObject jSONObject2 = jSONObject.getJSONObject("Data");
                if (jSONObject2.has("Link") && !TextUtils.isEmpty(jSONObject2.getString("Link"))) {
                    this.a.p = jSONObject2.getString("Link");
                }
                if (jSONObject2.has("PackageName")) {
                    this.a.q = jSONObject2.getString("PackageName");
                }
                if (jSONObject2.has("ActivityQuest")) {
                    this.a.r = jSONObject2.getString("ActivityQuest");
                }
                if (jSONObject2.has("ActivityNews")) {
                    this.a.s = jSONObject2.getString("ActivityNews");
                }
            }
            ms.a("CHECK_APP_SCOIN_UPDATE", "SUCCESS", "");
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}