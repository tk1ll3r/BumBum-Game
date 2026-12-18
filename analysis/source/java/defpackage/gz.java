package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class gz implements Response.ErrorListener {
    private /* synthetic */ gs a;

    gz(gs gsVar) {
        this.a = gsVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        this.a.l.setRefreshing(false);
        this.a.m.setVisibility(8);
        this.a.j.setEmptyView(this.a.n);
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_NOTIFICATION", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_NOTIFICATION", "CONNECTION_ERROR", "");
        }
        d.a(this.a.b, this.a.b.getString(R.string.maintain_error_message));
    }
}