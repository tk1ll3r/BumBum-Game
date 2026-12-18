package defpackage;

import android.content.DialogInterface;

/* JADX INFO: loaded from: classes.dex */
final class il implements DialogInterface.OnClickListener {
    il(ij ijVar) {
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
    }
}