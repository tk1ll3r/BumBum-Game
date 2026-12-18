package defpackage;

import android.app.Activity;
import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;

/* JADX INFO: loaded from: classes.dex */
final class ew implements Response.ErrorListener {
    private /* synthetic */ eu a;

    ew(eu euVar) {
        this.a = euVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_DEVICE_HISTORY", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_DEVICE_HISTORY", "CONNECTION_ERROR", "");
        }
        this.a.i.setVisibility(0);
    }
}