package defpackage;

import android.content.Context;
import android.os.Bundle;
import com.android.volley.Response;
import com.appsflyer.MonitorMessages;
import com.facebook.share.internal.ShareConstants;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class aq implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ Context b;

    public aq(ScoinGameSDK scoinGameSDK, Context context) {
        this.a = scoinGameSDK;
        this.b = context;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.j.b(this.a.k, jSONObject.toString());
        try {
            int iOptInt = jSONObject.optInt("Status");
            if (iOptInt <= 0) {
                ms.a("GET_INVITED_FB_LIST", MonitorMessages.ERROR, String.valueOf(iOptInt));
                return;
            }
            if (jSONObject.has("DataFB")) {
                this.a.t = "";
                this.a.t = jSONObject.getString("DataFB");
                this.a.j.b(this.a.k, this.a.t);
                Bundle bundle = new Bundle();
                bundle.putString("message", "Mời bạn chơi game");
                bundle.putString(ShareConstants.WEB_DIALOG_PARAM_EXCLUSIONS, this.a.t);
                ScoinGameSDK.a(this.a, this.b, "apprequests", bundle, ScoinGameSDK.i(this.a));
            }
            ms.a("GET_INVITED_FB_LIST", "SUCCESS", "");
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}