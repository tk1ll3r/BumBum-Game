package defpackage;

import android.content.Context;
import android.text.TextUtils;
import android.widget.Toast;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class ar implements Response.ErrorListener {
    private final /* synthetic */ Context a;

    public ar(ScoinGameSDK scoinGameSDK, Context context) {
        this.a = context;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_INVITED_FB_LIST", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_INVITED_FB_LIST", "CONNECTION_ERROR", "");
        }
        Toast.makeText(this.a, "Có lỗi xảy ra. Vui lòng thử lại", 0).show();
    }
}