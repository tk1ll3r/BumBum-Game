package defpackage;

import android.content.DialogInterface;

/* JADX INFO: loaded from: classes.dex */
final class v implements DialogInterface.OnClickListener {
    private /* synthetic */ u a;
    private final /* synthetic */ om b;

    v(u uVar, om omVar) {
        this.a = uVar;
        this.b = omVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        switch (i) {
            case -2:
                dialogInterface.dismiss();
                break;
            case -1:
                this.a.a.d.b("TAG", Long.parseLong(this.b.a), this.a.a.e, t.a(this.a.a, this.b), t.d(this.a.a));
                break;
        }
    }
}