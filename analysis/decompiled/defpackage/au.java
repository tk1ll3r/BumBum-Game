package defpackage;

import android.content.Context;
import android.util.Log;
import com.facebook.FacebookCallback;
import com.facebook.FacebookException;
import com.facebook.share.widget.GameRequestDialog;
import com.vtcmobile.gamesdk.callback.OnInviteFBListener;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class au implements FacebookCallback {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ OnInviteFBListener b;

    public au(ScoinGameSDK scoinGameSDK, OnInviteFBListener onInviteFBListener) {
        this.a = scoinGameSDK;
        this.b = onInviteFBListener;
    }

    @Override // com.facebook.FacebookCallback
    public final /* synthetic */ void onSuccess(Object obj) {
        GameRequestDialog.Result result = (GameRequestDialog.Result) obj;
        Log.e("a", result.getRequestId());
        if (result == null || result.getRequestRecipients().size() <= 0) {
            return;
        }
        this.a.e.f(result.getRequestId(), result.getRequestRecipients().toString(), this.a.f.d(), pp.b((Context) this.a.b), ScoinGameSDK.j(this.a), ScoinGameSDK.k(this.a));
        this.b.onSuccess(result.getRequestId(), result.getRequestRecipients().size());
    }

    @Override // com.facebook.FacebookCallback
    public final void onCancel() {
    }

    @Override // com.facebook.FacebookCallback
    public final void onError(FacebookException facebookException) {
    }
}