package defpackage;

import com.android.volley.Response;
import com.appsflyer.MonitorMessages;
import com.facebook.internal.NativeProtocol;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class am implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;

    public am(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.j.b(this.a.k, jSONObject.toString());
        try {
            int i = jSONObject.getInt(NativeProtocol.BRIDGE_ARG_ERROR_CODE);
            if (jSONObject.getBoolean("status") && i == 0) {
                ms.a("LOG_FB_EVENT", "SUCCESS", "");
            } else if (i != -2) {
                ms.a("LOG_FB_EVENT", MonitorMessages.ERROR, jSONObject.getString("message"));
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}