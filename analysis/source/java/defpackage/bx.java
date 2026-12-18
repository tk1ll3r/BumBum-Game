package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.callback.OnGetGameRatingListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class bx implements Response.ErrorListener {
    private final /* synthetic */ OnGetGameRatingListener a;

    public bx(ScoinGameSDK scoinGameSDK, OnGetGameRatingListener onGetGameRatingListener) {
        this.a = onGetGameRatingListener;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_RATING", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_RATING", "CONNECTION_ERROR", "");
        }
        this.a.onError();
    }
}