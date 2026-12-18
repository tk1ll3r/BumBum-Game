package defpackage;

import android.content.DialogInterface;

/* JADX INFO: loaded from: classes.dex */
final class kt implements DialogInterface.OnClickListener {
    private /* synthetic */ ks a;

    kt(ks ksVar) {
        this.a = ksVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
        this.a.a.e.a(this.a.a.h, this.a.a.c.e(), this.a.a.m.getText().toString().trim(), kr.b(this.a.a), kr.c(this.a.a));
    }
}