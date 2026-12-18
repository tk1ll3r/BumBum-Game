package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.callback.OnUploadImageListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class bt implements Response.ErrorListener {
    private final /* synthetic */ OnUploadImageListener a;

    public bt(ScoinGameSDK scoinGameSDK, OnUploadImageListener onUploadImageListener) {
        this.a = onUploadImageListener;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("UPLOAD_IMAGE", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("UPLOAD_IMAGE", "CONNECTION_ERROR", "");
        }
        this.a.onError();
    }
}