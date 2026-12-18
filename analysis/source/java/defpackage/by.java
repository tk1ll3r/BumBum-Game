package defpackage;

import com.android.volley.Response;
import com.facebook.share.internal.ShareConstants;
import com.vtcmobile.gamesdk.callback.OnGetGameReminderListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class by implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ OnGetGameReminderListener b;

    public by(ScoinGameSDK scoinGameSDK, OnGetGameReminderListener onGetGameReminderListener) {
        this.a = scoinGameSDK;
        this.b = onGetGameReminderListener;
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
                if (jSONObject2.has("reminder")) {
                    this.b.onSuccess(jSONObject2.getString("reminder"));
                }
            } catch (JSONException e2) {
                e2.printStackTrace();
            }
        }
    }
}