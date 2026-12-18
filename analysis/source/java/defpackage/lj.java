package defpackage;

import android.app.Activity;
import android.content.DialogInterface;
import de.greenrobot.event.EventBus;

/* JADX INFO: loaded from: classes.dex */
final class lj implements DialogInterface.OnClickListener {
    private /* synthetic */ li a;

    lj(li liVar) {
        this.a = liVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
        ((Activity) this.a.a.b).finish();
        EventBus.getDefault().post(new nb(""));
    }
}