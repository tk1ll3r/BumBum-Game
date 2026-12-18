package defpackage;

import android.app.Activity;
import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;

/* JADX INFO: loaded from: classes.dex */
final class lg implements Response.ErrorListener {
    private /* synthetic */ le a;

    lg(le leVar) {
        this.a = leVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_OTP", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_OTP", "CONNECTION_ERROR", "");
        }
        d.a(this.a.b, "Có lỗi xảy ra. Vui lòng thử lại sau !");
    }
}