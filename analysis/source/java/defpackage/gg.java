package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.support.v4.content.LocalBroadcastManager;
import android.text.TextUtils;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.models.ScoinSession;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class gg implements Response.Listener {
    private /* synthetic */ fy a;
    private final /* synthetic */ ScoinSession b;

    gg(fy fyVar, ScoinSession scoinSession) {
        this.a = fyVar;
        this.b = scoinSession;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        ms.a("GET_USERINFO", "SUCCESS", "LOGIN");
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (z && i == 0) {
                JSONObject jSONObject2 = jSONObject.getJSONObject("data");
                if (!jSONObject2.has("mobile") || "null".equals(jSONObject2.getString("mobile")) || TextUtils.isEmpty(jSONObject2.getString("mobile"))) {
                    fy.c(this.a, this.b);
                } else {
                    Intent intent = new Intent("com.scoin.login.success");
                    Bundle bundle = new Bundle();
                    bundle.putParcelable("com.vtcmobile.gamesdk.user", this.b);
                    intent.putExtras(bundle);
                    LocalBroadcastManager.getInstance(this.a.getActivity()).sendBroadcast(intent);
                }
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}