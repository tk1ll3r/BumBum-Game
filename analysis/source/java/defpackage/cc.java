package defpackage;

import android.content.Context;
import android.text.TextUtils;
import com.facebook.AccessToken;
import com.facebook.FacebookCallback;
import com.facebook.FacebookException;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import java.util.Arrays;

/* JADX INFO: loaded from: classes.dex */
public final class cc implements FacebookCallback {
    public String a = "";
    private Context b;
    private /* synthetic */ ScoinGameSDK c;

    public cc(ScoinGameSDK scoinGameSDK, Context context) {
        this.c = scoinGameSDK;
        this.b = context;
    }

    @Override // com.facebook.FacebookCallback
    public final void onCancel() {
    }

    @Override // com.facebook.FacebookCallback
    public final void onError(FacebookException facebookException) {
    }

    @Override // com.facebook.FacebookCallback
    public final void onSuccess(Object obj) {
        try {
            if (!TextUtils.equals("INVITE", this.a)) {
                TextUtils.equals("SHARE", this.a);
            } else if (pp.a(AccessToken.getCurrentAccessToken(), Arrays.asList("public_profile", "email", "user_friends"))) {
                this.c.e.l(this.c.f.d(), pp.b(this.b), ScoinGameSDK.a(this.c, this.b), ScoinGameSDK.b(this.c, this.b));
            }
        } catch (Exception e) {
        }
    }
}