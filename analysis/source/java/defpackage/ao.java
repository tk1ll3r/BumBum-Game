package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.callback.TransactionStatusCallback;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class ao implements Response.ErrorListener {
    private final /* synthetic */ TransactionStatusCallback a;

    public ao(ScoinGameSDK scoinGameSDK, TransactionStatusCallback transactionStatusCallback) {
        this.a = transactionStatusCallback;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        this.a.onTransactionError("Network Error");
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_USER_BALANCE", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_USER_BALANCE", "CONNECTION_ERROR", "");
        }
    }
}