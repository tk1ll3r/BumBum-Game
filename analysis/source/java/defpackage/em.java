package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class em implements Response.ErrorListener {
    private /* synthetic */ ej a;

    em(ej ejVar) {
        this.a = ejVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        this.a.l.setRefreshing(false);
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_CONVERSATION", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_CONVERSATION", "CONNECTION_ERROR", "");
        }
        d.a(this.a.b, this.a.b.getString(R.string.maintain_error_message));
    }
}