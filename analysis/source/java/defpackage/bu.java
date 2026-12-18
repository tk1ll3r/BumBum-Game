package defpackage;

import com.android.volley.Response;
import com.facebook.share.internal.ShareConstants;
import com.vtcmobile.gamesdk.callback.OnGetGameRatingListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class bu implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ OnGetGameRatingListener b;

    public bu(ScoinGameSDK scoinGameSDK, OnGetGameRatingListener onGetGameRatingListener) {
        this.a = scoinGameSDK;
        this.b = onGetGameRatingListener;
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
        ms.a("GET_RATING", "SUCCESS", "");
        if (jSONObject.has(ShareConstants.WEB_DIALOG_PARAM_DATA)) {
            try {
                JSONObject jSONObject2 = jSONObject.getJSONObject(ShareConstants.WEB_DIALOG_PARAM_DATA);
                if (jSONObject2.has("rating")) {
                    this.b.onSuccess(jSONObject2.getString("rating"));
                }
            } catch (JSONException e2) {
                e2.printStackTrace();
            }
        }
    }
}