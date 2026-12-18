package defpackage;

import android.util.Log;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import com.vtcmobile.gamesdk.models.NotificationModel;
import java.util.Iterator;
import java.util.List;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class bo implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;

    public bo(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        Log.d(this.a.k, jSONObject.toString());
        try {
            if (jSONObject.getInt("Status") > 0) {
                ms.a("GET_NOTIFICATION", "SUCCESS", "");
                List list = NotificationModel.getList(jSONObject);
                if (list == null || list.size() <= 0) {
                    return;
                }
                this.a.s = 0;
                Iterator it = list.iterator();
                while (it.hasNext()) {
                    if (!((NotificationModel) it.next()).f) {
                        this.a.s++;
                    }
                }
                ScoinGameSDK.a(this.a, this.a.s, this.a.r, this.a.b);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}