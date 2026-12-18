package defpackage;

import android.content.Intent;
import android.os.Bundle;
import android.support.v4.content.LocalBroadcastManager;
import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.common.ScoinAction;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import com.vtcmobile.gamesdk.models.ScoinSession;

/* JADX INFO: loaded from: classes.dex */
public final class bd implements Response.ErrorListener {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ ScoinSession b;

    public bd(ScoinGameSDK scoinGameSDK, ScoinSession scoinSession) {
        this.a = scoinGameSDK;
        this.b = scoinSession;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        try {
            if (!this.a.b.isFinishing() && this.a.g != null && this.a.g.isShowing()) {
                this.a.g.dismiss();
            }
        } catch (Exception e) {
        }
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_USERINFO", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_USERINFO", "CONNECTION_ERROR", "");
        }
        Intent intent = new Intent(ScoinAction.LOGIN_SUCCESS_ACTION);
        Bundle bundle = new Bundle();
        bundle.putParcelable("com.vtcmobile.gamesdk.user", this.b);
        intent.putExtras(bundle);
        LocalBroadcastManager.getInstance(this.a.b).sendBroadcast(intent);
    }
}