package defpackage;

import android.accounts.Account;
import android.app.Activity;
import android.content.DialogInterface;
import android.os.Bundle;
import android.os.Handler;

/* JADX INFO: loaded from: classes.dex */
final class ji implements DialogInterface.OnClickListener {
    private /* synthetic */ jh a;
    private final /* synthetic */ Account[] b;

    ji(jh jhVar, Account[] accountArr) {
        this.a = jhVar;
        this.b = accountArr;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        this.a.a.f.show();
        this.a.a.f.setContentView(this.a.a.g);
        this.a.a.s.getAuthToken(this.b[i], "oauth2:https://www.googleapis.com/auth/plus.login https://www.googleapis.com/auth/plus.me https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile", new Bundle(), (Activity) this.a.a.b, new jr(this.a.a, true, (byte) 0), new Handler());
    }
}