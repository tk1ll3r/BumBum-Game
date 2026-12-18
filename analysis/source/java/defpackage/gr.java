package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class gr implements Response.ErrorListener {
    private /* synthetic */ gl a;

    gr(gl glVar) {
        this.a = glVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        this.a.l.setRefreshing(false);
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_LIST_ISSUE", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_LIST_ISSUE", "CONNECTION_ERROR", "");
        }
        this.a.o.setVisibility(0);
        this.a.m.setVisibility(8);
        this.a.n.setVisibility(8);
        d.a(this.a.b, this.a.b.getString(R.string.maintain_error_message));
    }
}