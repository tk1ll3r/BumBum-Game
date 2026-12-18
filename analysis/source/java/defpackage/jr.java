package defpackage;

import android.accounts.AccountManagerCallback;
import android.accounts.AccountManagerFuture;
import android.accounts.AuthenticatorException;
import android.accounts.OperationCanceledException;
import android.content.Intent;
import android.os.Bundle;
import com.android.volley.toolbox.JsonObjectRequest;
import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
final class jr implements AccountManagerCallback {
    private Boolean a;
    private /* synthetic */ je b;

    private jr(je jeVar, Boolean bool) {
        this.b = jeVar;
        this.a = bool;
    }

    /* synthetic */ jr(je jeVar, Boolean bool, byte b) {
        this(jeVar, bool);
    }

    @Override // android.accounts.AccountManagerCallback
    public final void run(AccountManagerFuture accountManagerFuture) {
        try {
            Intent intent = (Intent) ((Bundle) accountManagerFuture.getResult()).get("intent");
            if (intent != null) {
                this.b.startActivityForResult(intent, 18);
            } else {
                this.b.r = ((Bundle) accountManagerFuture.getResult()).getString("authtoken");
                mx.a().add(new JsonObjectRequest(0, "https://www.googleapis.com/userinfo/v2/me?access_token=" + this.b.r, null, je.a(this.b, this.a), je.b(this.b)));
            }
        } catch (AuthenticatorException e) {
            e.printStackTrace();
        } catch (OperationCanceledException e2) {
            e2.printStackTrace();
        } catch (IOException e3) {
            e3.printStackTrace();
        }
    }
}