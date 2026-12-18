package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.callback.OnGetUserBalanceListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class cb implements Response.ErrorListener {
    private final /* synthetic */ OnGetUserBalanceListener a;

    public cb(ScoinGameSDK scoinGameSDK, OnGetUserBalanceListener onGetUserBalanceListener) {
        this.a = onGetUserBalanceListener;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        this.a.onError();
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_USER_BALANCE", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_USER_BALANCE", "CONNECTION_ERROR", "");
        }
    }
}