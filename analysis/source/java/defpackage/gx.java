package defpackage;

import android.content.DialogInterface;

/* JADX INFO: loaded from: classes.dex */
final class gx implements DialogInterface.OnCancelListener {
    gx(gv gvVar) {
    }

    @Override // android.content.DialogInterface.OnCancelListener
    public final void onCancel(DialogInterface dialogInterface) {
        ms.a("DIALOG_SCOIN", "INSTALL_APP", "CANCEL");
    }
}