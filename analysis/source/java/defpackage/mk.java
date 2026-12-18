package defpackage;

import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class mk implements Response.ErrorListener {
    private /* synthetic */ mi a;

    mk(mi miVar) {
        this.a = miVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (this.a.a.r != null) {
            this.a.a.r.setImageResource(R.drawable.default_ava);
        }
    }
}