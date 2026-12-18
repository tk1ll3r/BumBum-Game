package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.support.v4.content.LocalBroadcastManager;
import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.models.ScoinSession;

/* JADX INFO: loaded from: classes.dex */
final class gh implements Response.ErrorListener {
    private /* synthetic */ fy a;
    private final /* synthetic */ ScoinSession b;

    gh(fy fyVar, ScoinSession scoinSession) {
        this.a = fyVar;
        this.b = scoinSession;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_USERINFO", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_USERINFO", "CONNECTION_ERROR", "");
        }
        Intent intent = new Intent("com.scoin.login.success");
        Bundle bundle = new Bundle();
        bundle.putParcelable("com.vtcmobile.gamesdk.user", this.b);
        intent.putExtras(bundle);
        LocalBroadcastManager.getInstance(this.a.getActivity()).sendBroadcast(intent);
    }
}