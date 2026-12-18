package defpackage;

import android.content.DialogInterface;

/* JADX INFO: loaded from: classes.dex */
final class lu implements DialogInterface.OnClickListener {
    lu(ll llVar) {
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
    }
}