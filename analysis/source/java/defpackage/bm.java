package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class bm implements Response.ErrorListener {
    public bm(ScoinGameSDK scoinGameSDK) {
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("REGISTER_GCM", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("REGISTER_GCM", "CONNECTION_ERROR", "");
        }
    }
}