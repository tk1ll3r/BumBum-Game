package defpackage;

import android.app.Activity;
import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class dg implements Response.ErrorListener {
    private /* synthetic */ db a;

    dg(db dbVar) {
        this.a = dbVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("LOCK_ACCOUNT_FOREIGNER", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("LOCK_ACCOUNT_FOREIGNER", "CONNECTION_ERROR", "");
        }
        d.a(this.a.getActivity(), this.a.getActivity().getString(R.string.maintain_error_message));
    }
}