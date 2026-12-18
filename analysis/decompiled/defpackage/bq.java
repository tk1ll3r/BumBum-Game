package defpackage;

import com.android.volley.Response;
import com.appsflyer.MonitorMessages;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class bq implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;

    public bq(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.j.b(String.valueOf(this.a.k) + "  REferrer", jSONObject.toString());
        try {
            if (!this.a.b.isFinishing() && this.a.g != null && this.a.g.isShowing()) {
                this.a.g.dismiss();
            }
        } catch (Exception e) {
        }
        try {
            int i = jSONObject.getInt("Status");
            this.a.f.e(true);
            this.a.f.l("");
            if (i <= 0) {
                ms.a("SEND_REFERRER", MonitorMessages.ERROR, String.valueOf(i));
            } else if (this.a.f != null) {
                ms.a("SEND_REFERRER", "SUCCESS", "");
            }
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}