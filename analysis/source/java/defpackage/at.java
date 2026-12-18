package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class at implements Response.ErrorListener {
    public at(ScoinGameSDK scoinGameSDK) {
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("STORE_FB_INVITE", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("STORE_FB_INVITE", "CONNECTION_ERROR", "");
        }
    }
}