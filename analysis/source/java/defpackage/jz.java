package defpackage;

import android.content.DialogInterface;

/* JADX INFO: loaded from: classes.dex */
final class jz implements DialogInterface.OnClickListener {
    jz(js jsVar) {
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
    }
}