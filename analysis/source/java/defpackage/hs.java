package defpackage;

import android.accounts.Account;
import android.content.DialogInterface;
import android.os.Bundle;
import android.os.Handler;

/* JADX INFO: loaded from: classes.dex */
final class hs implements DialogInterface.OnClickListener {
    private /* synthetic */ hr a;
    private final /* synthetic */ Account[] b;

    hs(hr hrVar, Account[] accountArr) {
        this.a = hrVar;
        this.b = accountArr;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        this.a.a.a("", true);
        this.a.a.x.getAuthToken(this.b[i], "oauth2:https://www.googleapis.com/auth/plus.login https://www.googleapis.com/auth/plus.me https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile", new Bundle(), this.a.a.getActivity(), new ie(this.a.a, (byte) 0), new Handler());
    }
}