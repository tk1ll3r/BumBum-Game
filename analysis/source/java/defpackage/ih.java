package defpackage;

import android.app.Activity;
import android.text.TextUtils;
import android.widget.Toast;
import com.android.volley.Response;
import com.android.volley.VolleyError;

/* JADX INFO: loaded from: classes.dex */
final class ih implements Response.ErrorListener {
    private /* synthetic */ Cif a;

    ih(Cif cif) {
        this.a = cif;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (!((Activity) this.a.b).isFinishing() && this.a.f != null && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_CONFIG", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_CONFIG", "CONNECTION_ERROR", "");
        }
        Toast.makeText(this.a.b, "Có lỗi xảy ra. Vui lòng thử lại sau !", 0).show();
        ((Activity) this.a.b).finish();
    }
}