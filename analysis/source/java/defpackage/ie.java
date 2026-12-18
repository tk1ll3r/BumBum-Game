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
final class ie implements AccountManagerCallback {
    private /* synthetic */ hh a;

    private ie(hh hhVar) {
        this.a = hhVar;
    }

    /* synthetic */ ie(hh hhVar, byte b) {
        this(hhVar);
    }

    @Override // android.accounts.AccountManagerCallback
    public final void run(AccountManagerFuture accountManagerFuture) {
        try {
            Intent intent = (Intent) ((Bundle) accountManagerFuture.getResult()).get("intent");
            if (intent != null) {
                this.a.startActivityForResult(intent, 18);
            } else {
                this.a.w = ((Bundle) accountManagerFuture.getResult()).getString("authtoken");
                mx.a().add(new JsonObjectRequest(0, "https://www.googleapis.com/userinfo/v2/me?access_token=" + this.a.w, null, hh.b(this.a), hh.c(this.a)));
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