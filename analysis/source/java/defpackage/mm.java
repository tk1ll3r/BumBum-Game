package defpackage;

import android.accounts.Account;
import android.app.Activity;
import android.content.DialogInterface;
import android.os.Bundle;
import android.os.Handler;

/* JADX INFO: loaded from: classes.dex */
final class mm implements DialogInterface.OnClickListener {
    private /* synthetic */ ll a;
    private final /* synthetic */ Account[] b;

    mm(ll llVar, Account[] accountArr) {
        this.a = llVar;
        this.b = accountArr;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        this.a.a("", true);
        Bundle bundle = new Bundle();
        this.a.E.getAuthToken(this.b[i], "oauth2:https://www.googleapis.com/auth/plus.login https://www.googleapis.com/auth/plus.me https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile", bundle, (Activity) this.a.b, new mo(this.a, false, (byte) 0), new Handler());
    }
}