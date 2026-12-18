package defpackage;

import android.app.Activity;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.models.ScoinSession;
import de.greenrobot.event.EventBus;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class kv implements Response.Listener {
    private /* synthetic */ kr a;

    kv(kr krVar) {
        this.a = krVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (z && i == 0) {
                ms.a("LOGIN", "SUCCESS", "");
                ScoinSession scoinSessionA = ScoinSession.a(jSONObject);
                if (scoinSessionA != null) {
                    this.a.c.a(scoinSessionA);
                    ((Activity) this.a.b).finish();
                    EventBus.getDefault().post(new nb(""));
                }
            } else {
                ms.a("LOGIN", "ERROR", jSONObject.getString("message"));
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}