package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;

/* JADX INFO: loaded from: classes.dex */
final class io implements Response.ErrorListener {
    io(ii iiVar) {
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("ADD_ID_PASSPORT", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("ADD_ID_PASSPORT", "CONNECTION_ERROR", "");
        }
    }
}