package defpackage;

import android.app.Activity;
import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import de.greenrobot.event.EventBus;

/* JADX INFO: loaded from: classes.dex */
final class kw implements Response.ErrorListener {
    private /* synthetic */ kr a;

    kw(kr krVar) {
        this.a = krVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("LOGIN", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("LOGIN", "CONNECTION_ERROR", "");
        }
        ((Activity) this.a.b).finish();
        EventBus.getDefault().post(new nb(""));
    }
}