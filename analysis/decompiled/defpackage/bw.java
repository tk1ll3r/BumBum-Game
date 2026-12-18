package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.callback.OnGetGameStateListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class bw implements Response.ErrorListener {
    private final /* synthetic */ OnGetGameStateListener a;

    public bw(ScoinGameSDK scoinGameSDK, OnGetGameStateListener onGetGameStateListener) {
        this.a = onGetGameStateListener;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_CONFIG", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_CONFIG", "CONNECTION_ERROR", "");
        }
        this.a.onError();
    }
}