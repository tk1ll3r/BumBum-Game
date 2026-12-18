package defpackage;

import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class x implements Response.ErrorListener {
    private /* synthetic */ t a;

    x(t tVar) {
        this.a = tVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        d.a(this.a.c, this.a.c.getString(R.string.maintain_error_message));
    }
}