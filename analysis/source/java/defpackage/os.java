package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.notification.GcmIntentService;

/* JADX INFO: loaded from: classes.dex */
public final class os implements Response.ErrorListener {
    private /* synthetic */ GcmIntentService a;

    public os(GcmIntentService gcmIntentService) {
        this.a = gcmIntentService;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("PUSH_NOTIFICATION_COUNTER", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("PUSH_NOTIFICATION_COUNTER", "CONNECTION_ERROR", "");
        }
        GcmIntentService.a(this.a).c("COUNTER", "ERROR");
    }
}