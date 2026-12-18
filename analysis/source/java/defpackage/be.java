package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class be implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;

    public be(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.j.b(this.a.k, jSONObject.toString());
        try {
            if (jSONObject.getBoolean("status")) {
                ms.a("CHECK_UPDATE", "SUCCESS", "");
                if (jSONObject.getBoolean("status")) {
                    JSONObject jSONObject2 = jSONObject.getJSONObject("update");
                    if (jSONObject2.has("version") && Integer.parseInt(jSONObject2.getString("version")) > pp.c(this.a.b)) {
                        oj ojVarA = oj.a(jSONObject2);
                        if (TextUtils.equals(ojVarA.a, "normal_update")) {
                            if (this.a.f()) {
                                ScoinGameSDK scoinGameSDK = this.a;
                                d.b(scoinGameSDK.b, "Thông báo", "Có cập nhật phiên bản mới", new bg(scoinGameSDK, ojVarA));
                            }
                        } else if (TextUtils.equals(ojVarA.a, "force_update")) {
                            ScoinGameSDK scoinGameSDK2 = this.a;
                            d.b(scoinGameSDK2.b, "Thông báo", "Có cập nhật phiên bản mới", new bg(scoinGameSDK2, ojVarA));
                        }
                    }
                }
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}