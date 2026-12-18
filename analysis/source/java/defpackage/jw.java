package defpackage;

import android.content.DialogInterface;

/* JADX INFO: loaded from: classes.dex */
final class jw implements DialogInterface.OnClickListener {
    jw(jv jvVar) {
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
    }
}