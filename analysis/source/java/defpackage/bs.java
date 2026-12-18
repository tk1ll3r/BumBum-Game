package defpackage;

import com.android.volley.Response;
import com.vtcmobile.gamesdk.callback.OnUploadImageListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class bs implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ OnUploadImageListener b;

    public bs(ScoinGameSDK scoinGameSDK, OnUploadImageListener onUploadImageListener) {
        this.a = scoinGameSDK;
        this.b = onUploadImageListener;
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
        ms.a("UPLOAD_IMAGE", "SUCCESS", "");
        this.b.onSuccess(jSONObject.optString("message"));
    }
}