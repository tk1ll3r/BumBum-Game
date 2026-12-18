package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;

/* JADX INFO: loaded from: classes.dex */
final class hb implements Response.ErrorListener {
    hb(gs gsVar) {
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("UPDATE_NOTIFICATION", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("UPDATE_NOTIFICATION", "CONNECTION_ERROR", "");
        }
    }
}