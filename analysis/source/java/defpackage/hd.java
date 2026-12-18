package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;

/* JADX INFO: loaded from: classes.dex */
final class hd implements Response.ErrorListener {
    hd(gs gsVar) {
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("CHECK_APP_SCOIN_UPDATE", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("CHECK_APP_SCOIN_UPDATE", "CONNECTION_ERROR", "");
        }
    }
}