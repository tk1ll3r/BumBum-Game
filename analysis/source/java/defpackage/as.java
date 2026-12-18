package defpackage;

import com.android.volley.Response;
import com.appsflyer.MonitorMessages;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class as implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;

    public as(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.j.b(this.a.k, jSONObject.toString());
        try {
            int i = jSONObject.getInt("Status");
            if (i > 0) {
                ms.a("STORE_FB_INVITE", "SUCCESS", "");
            } else {
                ms.a("STORE_FB_INVITE", MonitorMessages.ERROR, String.valueOf(i));
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}