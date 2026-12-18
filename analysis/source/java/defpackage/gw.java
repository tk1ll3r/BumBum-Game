package defpackage;

import android.content.DialogInterface;
import android.content.Intent;
import android.net.Uri;

/* JADX INFO: loaded from: classes.dex */
final class gw implements DialogInterface.OnClickListener {
    private /* synthetic */ gv a;

    gw(gv gvVar) {
        this.a = gvVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        try {
            ms.a("DIALOG_SCOIN", "INSTALL_APP", "OPEN_GGPLAY");
            Intent intent = new Intent("android.intent.action.VIEW");
            intent.setData(Uri.parse(this.a.a.p));
            this.a.a.b.startActivity(intent);
        } catch (Exception e) {
        }
    }
}