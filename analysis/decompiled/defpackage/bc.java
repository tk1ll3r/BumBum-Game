package defpackage;

import android.content.Intent;
import android.os.Bundle;
import android.support.v4.content.LocalBroadcastManager;
import android.text.TextUtils;
import com.android.volley.Response;
import com.facebook.internal.NativeProtocol;
import com.facebook.share.internal.ShareConstants;
import com.vtcmobile.gamesdk.common.ScoinAction;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import com.vtcmobile.gamesdk.models.ScoinSession;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class bc implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ ScoinSession b;

    public bc(ScoinGameSDK scoinGameSDK, ScoinSession scoinSession) {
        this.a = scoinGameSDK;
        this.b = scoinSession;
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
        ms.a("GET_USERINFO", "SUCCESS", "SDK");
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt(NativeProtocol.BRIDGE_ARG_ERROR_CODE);
            if (z && i == 0) {
                JSONObject jSONObject2 = jSONObject.getJSONObject(ShareConstants.WEB_DIALOG_PARAM_DATA);
                if (!jSONObject2.has("mobile") || "null".equals(jSONObject2.getString("mobile")) || TextUtils.isEmpty(jSONObject2.getString("mobile"))) {
                    ScoinGameSDK.c(this.a, this.b);
                } else {
                    Intent intent = new Intent(ScoinAction.LOGIN_SUCCESS_ACTION);
                    Bundle bundle = new Bundle();
                    bundle.putParcelable("com.vtcmobile.gamesdk.user", this.b);
                    intent.putExtras(bundle);
                    LocalBroadcastManager.getInstance(this.a.b).sendBroadcast(intent);
                }
            }
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}