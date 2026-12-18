package defpackage;

import android.app.Activity;
import android.content.DialogInterface;
import de.greenrobot.event.EventBus;

/* JADX INFO: loaded from: classes.dex */
final class jc implements DialogInterface.OnClickListener {
    private /* synthetic */ jb a;

    jc(jb jbVar) {
        this.a = jbVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        EventBus.getDefault().post(new nb(""));
        dialogInterface.dismiss();
        ((Activity) this.a.a.b).finish();
    }
}