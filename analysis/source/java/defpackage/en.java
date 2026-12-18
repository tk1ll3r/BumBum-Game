package defpackage;

import android.util.Log;
import com.android.volley.Response;
import de.greenrobot.event.EventBus;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class en implements Response.Listener {
    private /* synthetic */ ej a;

    en(ej ejVar) {
        this.a = ejVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        Log.d(this.a.h, jSONObject.toString());
        this.a.l.setRefreshing(false);
        try {
            if (jSONObject.getInt("Status") > 0) {
                ms.a("SEND_CHAT", "SUCCESS", "");
                ej ejVar = this.a;
                ejVar.b(ejVar.o);
                this.a.v.setText("");
                this.a.A = null;
                this.a.z = "";
                EventBus.getDefault().post(new na(""));
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}