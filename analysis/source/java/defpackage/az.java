package defpackage;

import android.content.Intent;
import android.os.Bundle;
import android.support.v4.content.LocalBroadcastManager;
import android.text.TextUtils;
import com.android.volley.Response;
import com.facebook.appevents.AppEventsConstants;
import com.facebook.internal.NativeProtocol;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.common.ScoinAction;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import com.vtcmobile.gamesdk.models.ScoinSession;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class az implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;

    public az(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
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
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt(NativeProtocol.BRIDGE_ARG_ERROR_CODE);
            if (!z || i != 0) {
                this.a.f.b();
                Intent intent = new Intent(this.a.b, (Class<?>) AuthenActivity.class);
                Bundle bundle = new Bundle();
                bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) this.a.i.b);
                if (this.a.i != null && !TextUtils.isEmpty(this.a.i.e)) {
                    bundle.putString("com.vtcmobile.gamesdk.app.status", this.a.i.e);
                }
                intent.putExtras(bundle);
                this.a.b.startActivity(intent);
                return;
            }
            ms.a("CHECK_DEVICE", "SUCCESS", "");
            ScoinSession scoinSessionA = ScoinSession.a(jSONObject);
            if (jSONObject.has("first_login") && jSONObject.getInt("first_login") == 1) {
                if (TextUtils.isEmpty(this.a.f.t())) {
                    new ba(this).execute(new Void[0]);
                } else {
                    this.a.e.h(this.a.f.d(), this.a.f.e(), this.a.f.t(), AppEventsConstants.EVENT_NAME_COMPLETED_REGISTRATION, AppEventsConstants.EVENT_PARAM_VALUE_NO, ScoinGameSDK.u(this.a), ScoinGameSDK.v(this.a));
                }
            }
            if (scoinSessionA != null) {
                this.a.f.a(scoinSessionA);
                this.a.f.a(this.a.f.m() + 1);
                this.a.e.h(this.a.k, this.a.f.d(), ScoinGameSDK.w(this.a), ScoinGameSDK.x(this.a));
                ScoinGameSDK.a(this.a, scoinSessionA.userName, scoinSessionA.userId);
                if (this.a.f.m() % ov.f == 0 && scoinSessionA.accountType == 0) {
                    this.a.e.a(this.a.k, this.a.f.k(), ScoinGameSDK.a(this.a, scoinSessionA), ScoinGameSDK.b(this.a, scoinSessionA));
                    return;
                }
                Intent intent2 = new Intent(ScoinAction.LOGIN_SUCCESS_ACTION);
                Bundle bundle2 = new Bundle();
                bundle2.putParcelable("com.vtcmobile.gamesdk.user", scoinSessionA);
                intent2.putExtras(bundle2);
                LocalBroadcastManager.getInstance(this.a.b).sendBroadcast(intent2);
            }
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}