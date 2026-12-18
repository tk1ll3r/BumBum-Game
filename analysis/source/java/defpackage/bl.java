package defpackage;

import com.android.volley.Response;
import com.appsflyer.MonitorMessages;
import com.facebook.internal.NativeProtocol;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class bl implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;

    public bl(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.j.b(this.a.k, jSONObject.toString());
        try {
            if (jSONObject.getInt(NativeProtocol.BRIDGE_ARG_ERROR_CODE) == 0) {
                ms.a("REGISTER_GCM", "SUCCESS", "");
            } else {
                ms.a("REGISTER_GCM", MonitorMessages.ERROR, "");
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}