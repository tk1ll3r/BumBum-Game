package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.callback.OnGetGameReminderListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class bz implements Response.ErrorListener {
    private final /* synthetic */ OnGetGameReminderListener a;

    public bz(ScoinGameSDK scoinGameSDK, OnGetGameReminderListener onGetGameReminderListener) {
        this.a = onGetGameReminderListener;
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