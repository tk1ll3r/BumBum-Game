package defpackage;

import android.accounts.Account;
import android.content.DialogInterface;
import android.os.Bundle;
import android.os.Handler;

/* JADX INFO: loaded from: classes.dex */
final class fz implements DialogInterface.OnClickListener {
    private /* synthetic */ fy a;
    private final /* synthetic */ Account[] b;

    fz(fy fyVar, Account[] accountArr) {
        this.a = fyVar;
        this.b = accountArr;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        this.a.a("", true);
        this.a.l.getAuthToken(this.b[i], "oauth2:https://www.googleapis.com/auth/plus.login https://www.googleapis.com/auth/plus.me https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile", new Bundle(), this.a.getActivity(), new gk(this.a, (byte) 0), new Handler());
    }
}