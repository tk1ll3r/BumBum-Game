package defpackage;

import android.content.Context;
import android.util.Log;
import com.facebook.FacebookCallback;
import com.facebook.FacebookException;
import com.facebook.appevents.AppEventsConstants;
import com.facebook.login.LoginManager;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class ap implements FacebookCallback {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ Context b;

    public ap(ScoinGameSDK scoinGameSDK, Context context) {
        this.a = scoinGameSDK;
        this.b = context;
    }

    @Override // com.facebook.FacebookCallback
    public final void onCancel() {
        Log.e("cancel", AppEventsConstants.EVENT_PARAM_VALUE_YES);
        LoginManager.getInstance().logOut();
    }

    @Override // com.facebook.FacebookCallback
    public final void onError(FacebookException facebookException) {
        Log.e("eee", facebookException.toString());
    }

    @Override // com.facebook.FacebookCallback
    public final /* synthetic */ void onSuccess(Object obj) {
        this.a.e.l(this.a.f.d(), pp.b(this.b), ScoinGameSDK.a(this.a, this.b), ScoinGameSDK.b(this.a, this.b));
    }
}