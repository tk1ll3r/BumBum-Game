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
final class mo implements AccountManagerCallback {
    private Boolean a;
    private /* synthetic */ ll b;

    private mo(ll llVar, Boolean bool) {
        this.b = llVar;
        this.a = bool;
    }

    /* synthetic */ mo(ll llVar, Boolean bool, byte b) {
        this(llVar, bool);
    }

    @Override // android.accounts.AccountManagerCallback
    public final void run(AccountManagerFuture accountManagerFuture) {
        try {
            Intent intent = (Intent) ((Bundle) accountManagerFuture.getResult()).get("intent");
            if (intent != null) {
                this.b.startActivityForResult(intent, 18);
            } else {
                this.b.D = ((Bundle) accountManagerFuture.getResult()).getString("authtoken");
                mx.a().add(new JsonObjectRequest(0, "https://www.googleapis.com/userinfo/v2/me?access_token=" + this.b.D, null, ll.a(this.b, this.a), ll.b(this.b)));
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