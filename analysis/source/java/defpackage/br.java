package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class br implements Response.ErrorListener {
    private /* synthetic */ ScoinGameSDK a;

    public br(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        this.a.j.b(String.valueOf(this.a.k) + "  REferrer", "ERRROR");
        if (this.a.f != null) {
            this.a.f.e(false);
        }
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("SEND_REFERRER", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("SEND_REFERRER", "CONNECTION_ERROR", "");
        }
    }
}