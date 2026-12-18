package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;

/* JADX INFO: loaded from: classes.dex */
final class ga implements Response.ErrorListener {
    ga(fy fyVar) {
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