package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class bf implements Response.ErrorListener {
    public bf(ScoinGameSDK scoinGameSDK) {
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("CHECK_UPDATE", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("CHECK_UPDATE", "CONNECTION_ERROR", "");
        }
    }
}