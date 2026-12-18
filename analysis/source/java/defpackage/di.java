package defpackage;

import android.app.Activity;
import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;

/* JADX INFO: loaded from: classes.dex */
final class di implements Response.ErrorListener {
    private /* synthetic */ db a;

    di(db dbVar) {
        this.a = dbVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        this.a.m.setEnabled(true);
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_MISSED_CALL", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_MISSED_CALL", "CONNECTION_ERROR", "");
        }
    }
}