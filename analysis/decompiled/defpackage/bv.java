package defpackage;

import com.android.volley.Response;
import com.facebook.share.internal.ShareConstants;
import com.vtcmobile.gamesdk.callback.OnGetGameStateListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class bv implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ OnGetGameStateListener b;

    public bv(ScoinGameSDK scoinGameSDK, OnGetGameStateListener onGetGameStateListener) {
        this.a = scoinGameSDK;
        this.b = onGetGameStateListener;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.j.b(this.a.k, jSONObject.toString());
        try {
            if (!this.a.b.isFinishing() && this.a.g != null && this.a.g.isShowing()) {
                this.a.g.dismiss();
            }
        } catch (Exception e) {
        }
        pp.a(jSONObject.toString(), this.a.b.getPackageName(), "config.sdk");
        ms.a("GET_CONFIG", "SUCCESS", "");
        if (jSONObject.has(ShareConstants.WEB_DIALOG_PARAM_DATA)) {
            try {
                JSONObject jSONObject2 = jSONObject.getJSONObject(ShareConstants.WEB_DIALOG_PARAM_DATA);
                if (jSONObject2.has("app_status")) {
                    this.b.onSuccess(jSONObject2.getString("app_status"));
                }
            } catch (JSONException e2) {
                e2.printStackTrace();
            }
        }
        this.b.onSuccess(jSONObject.optString("message"));
    }
}