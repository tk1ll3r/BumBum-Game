package defpackage;

import com.android.volley.Response;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import com.vtcmobile.gamesdk.widgets.BadgeView;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class ha implements Response.Listener {
    private /* synthetic */ gs a;

    ha(gs gsVar) {
        this.a = gsVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        BadgeView badgeView;
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.a(this.a.h, jSONObject.toString());
        try {
            int i = jSONObject.getInt("Status");
            if (i <= 0) {
                ms.a("UPDATE_NOTIFICATION", "ERROR", String.valueOf(i));
                return;
            }
            if (ScoinGameSDK.getInstance().getFloatButton() != null && (badgeView = ScoinGameSDK.getInstance().getFloatButton().b) != null) {
                badgeView.a(-1);
            }
            ms.a("UPDATE_NOTIFICATION", "SUCCESS", "");
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}