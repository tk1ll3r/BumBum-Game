package defpackage;

import android.content.DialogInterface;

/* JADX INFO: loaded from: classes.dex */
final class hw implements DialogInterface.OnClickListener {
    hw(hu huVar) {
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
    }
}