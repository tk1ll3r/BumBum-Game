package defpackage;

import android.os.Bundle;
import android.util.Log;
import com.facebook.FacebookCallback;
import com.facebook.FacebookException;
import com.facebook.GraphRequest;
import com.facebook.login.LoginResult;

/* JADX INFO: loaded from: classes.dex */
final class hi implements FacebookCallback {
    private /* synthetic */ hh a;

    hi(hh hhVar) {
        this.a = hhVar;
    }

    @Override // com.facebook.FacebookCallback
    public final /* synthetic */ void onSuccess(Object obj) {
        LoginResult loginResult = (LoginResult) obj;
        Log.e(this.a.h, loginResult.getAccessToken().getToken());
        GraphRequest graphRequestNewMeRequest = GraphRequest.newMeRequest(loginResult.getAccessToken(), new hj(this));
        Bundle bundle = new Bundle();
        bundle.putString("fields", "id,email,gender,name,token_for_business");
        graphRequestNewMeRequest.setParameters(bundle);
        graphRequestNewMeRequest.executeAsync();
    }

    @Override // com.facebook.FacebookCallback
    public final void onCancel() {
    }

    @Override // com.facebook.FacebookCallback
    public final void onError(FacebookException facebookException) {
    }
}