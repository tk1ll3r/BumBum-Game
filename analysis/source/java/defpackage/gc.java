package defpackage;

import android.content.DialogInterface;

/* JADX INFO: loaded from: classes.dex */
final class gc implements DialogInterface.OnClickListener {
    gc(gb gbVar) {
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
    }
}