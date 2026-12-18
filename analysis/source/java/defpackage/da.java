package defpackage;

import android.app.Activity;
import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class da implements Response.ErrorListener {
    private /* synthetic */ cx a;

    da(cx cxVar) {
        this.a = cxVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (!((Activity) this.a.b).isFinishing() && this.a.f != null && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("ADD_PHONE_NUMBER_NATIVE", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("ADD_PHONE_NUMBER_NATIVE", "CONNECTION_ERROR", "");
        }
        d.a(this.a.b, this.a.b.getString(R.string.maintain_error_message));
    }
}