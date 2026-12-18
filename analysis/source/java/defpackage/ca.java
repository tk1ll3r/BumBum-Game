package defpackage;

import com.android.volley.Response;
import com.appsflyer.MonitorMessages;
import com.facebook.internal.NativeProtocol;
import com.facebook.share.internal.ShareConstants;
import com.vtcmobile.gamesdk.callback.OnGetUserBalanceListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class ca implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ OnGetUserBalanceListener b;

    public ca(ScoinGameSDK scoinGameSDK, OnGetUserBalanceListener onGetUserBalanceListener) {
        this.a = scoinGameSDK;
        this.b = onGetUserBalanceListener;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.j.b(this.a.k, jSONObject.toString());
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt(NativeProtocol.BRIDGE_ARG_ERROR_CODE);
            if (!z || i != 0) {
                String string = jSONObject.has("message") ? jSONObject.getString("message") : "";
                this.b.onError();
                ms.a("GET_USER_BALANCE", MonitorMessages.ERROR, string);
            } else {
                ms.a("GET_USER_BALANCE", "SUCCESS", "");
                JSONObject jSONObject2 = jSONObject.getJSONObject(ShareConstants.WEB_DIALOG_PARAM_DATA);
                if (jSONObject2.has("TotalScoin")) {
                    this.b.onSuccess(jSONObject2.getString("TotalScoin"));
                }
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}