package defpackage;

import android.accounts.Account;
import android.app.Activity;
import android.content.DialogInterface;
import android.os.Bundle;
import android.os.Handler;

/* JADX INFO: loaded from: classes.dex */
final class me implements DialogInterface.OnClickListener {
    private /* synthetic */ md a;
    private final /* synthetic */ Account[] b;

    me(md mdVar, Account[] accountArr) {
        this.a = mdVar;
        this.b = accountArr;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        this.a.a.a("", true);
        Bundle bundle = new Bundle();
        this.a.a.E.getAuthToken(this.b[i], "oauth2:https://www.googleapis.com/auth/plus.login https://www.googleapis.com/auth/plus.me https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile", bundle, (Activity) this.a.a.b, new mo(this.a.a, false, (byte) 0), new Handler());
    }
}