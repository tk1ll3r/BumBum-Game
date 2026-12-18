package defpackage;

import android.accounts.Account;
import android.content.DialogInterface;
import android.os.Bundle;
import android.os.Handler;

/* JADX INFO: loaded from: classes.dex */
final class hq implements DialogInterface.OnClickListener {
    private /* synthetic */ hh a;
    private final /* synthetic */ Account[] b;

    hq(hh hhVar, Account[] accountArr) {
        this.a = hhVar;
        this.b = accountArr;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        this.a.a("", true);
        this.a.x.getAuthToken(this.b[i], "oauth2:https://www.googleapis.com/auth/plus.login https://www.googleapis.com/auth/plus.me https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile", new Bundle(), this.a.getActivity(), new ie(this.a, (byte) 0), new Handler());
    }
}