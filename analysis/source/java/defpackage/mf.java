package defpackage;

import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class mf implements Response.ErrorListener {
    private /* synthetic */ ll a;

    mf(ll llVar) {
        this.a = llVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (this.a.r != null) {
            this.a.r.setImageResource(R.drawable.default_ava);
        }
    }
}