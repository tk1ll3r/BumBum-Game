package defpackage;

import android.app.Activity;
import android.os.Bundle;
import com.facebook.FacebookCallback;
import com.facebook.FacebookException;
import com.facebook.GraphRequest;
import com.facebook.login.LoginResult;

/* JADX INFO: loaded from: classes.dex */
final class jf implements FacebookCallback {
    private /* synthetic */ je a;

    jf(je jeVar) {
        this.a = jeVar;
    }

    @Override // com.facebook.FacebookCallback
    public final /* synthetic */ void onSuccess(Object obj) {
        GraphRequest graphRequestNewMeRequest = GraphRequest.newMeRequest(((LoginResult) obj).getAccessToken(), new jg(this));
        Bundle bundle = new Bundle();
        bundle.putString("fields", "id,email,gender,name,token_for_business");
        graphRequestNewMeRequest.setParameters(bundle);
        graphRequestNewMeRequest.executeAsync();
    }

    @Override // com.facebook.FacebookCallback
    public final void onCancel() {
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
    }

    @Override // com.facebook.FacebookCallback
    public final void onError(FacebookException facebookException) {
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
    }
}