package defpackage;

import android.accounts.Account;
import android.app.Activity;
import android.content.DialogInterface;
import android.os.Bundle;
import android.os.Handler;

/* JADX INFO: loaded from: classes.dex */
final class jj implements DialogInterface.OnClickListener {
    private /* synthetic */ je a;
    private final /* synthetic */ Account[] b;

    jj(je jeVar, Account[] accountArr) {
        this.a = jeVar;
        this.b = accountArr;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        this.a.f.show();
        this.a.f.setContentView(this.a.g);
        this.a.s.getAuthToken(this.b[i], "oauth2:https://www.googleapis.com/auth/plus.login https://www.googleapis.com/auth/plus.me https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile", new Bundle(), (Activity) this.a.b, new jr(this.a, true, (byte) 0), new Handler());
    }
}