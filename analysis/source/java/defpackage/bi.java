package defpackage;

import android.content.Intent;
import android.os.Bundle;
import android.support.v4.content.LocalBroadcastManager;
import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.common.ScoinAction;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes.dex */
public final class bi implements Response.ErrorListener {
    private /* synthetic */ ScoinGameSDK a;

    public bi(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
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
            ms.a("LOG_OUT", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("LOG_OUT", "CONNECTION_ERROR", "");
        }
        this.a.f.b();
        Intent intent = new Intent(this.a.b, (Class<?>) AuthenActivity.class);
        Bundle bundle = new Bundle();
        bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) this.a.i.b);
        if (this.a.i != null && !TextUtils.isEmpty(this.a.i.e)) {
            bundle.putString("com.vtcmobile.gamesdk.app.status", this.a.i.e);
        }
        intent.putExtras(bundle);
        this.a.b.startActivity(intent);
        LocalBroadcastManager.getInstance(this.a.b).sendBroadcast(new Intent(ScoinAction.LOGOUT_SUCCESS_ACTION));
    }
}