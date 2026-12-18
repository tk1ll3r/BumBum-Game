package defpackage;

import android.content.DialogInterface;

/* JADX INFO: loaded from: classes.dex */
final class lo implements DialogInterface.OnClickListener {
    lo(ll llVar) {
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
    }
}