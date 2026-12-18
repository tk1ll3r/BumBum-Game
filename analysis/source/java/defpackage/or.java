package defpackage;

import com.android.volley.Response;
import com.vtcmobile.gamesdk.notification.GcmIntentService;

/* JADX INFO: loaded from: classes.dex */
public final class or implements Response.Listener {
    private /* synthetic */ GcmIntentService a;
    private final /* synthetic */ int b;

    public or(GcmIntentService gcmIntentService, int i) {
        this.a = gcmIntentService;
        this.b = i;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        ms.a("PUSH_NOTIFICATION_COUNTER", "SUCCESS", new StringBuilder().append(this.b).toString());
        GcmIntentService.a(this.a).c("COUNTER", "SUCCESS");
    }
}