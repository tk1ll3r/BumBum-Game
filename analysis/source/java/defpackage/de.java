package defpackage;

import android.app.Activity;
import android.content.DialogInterface;
import de.greenrobot.event.EventBus;

/* JADX INFO: loaded from: classes.dex */
final class de implements DialogInterface.OnClickListener {
    private /* synthetic */ dd a;

    de(dd ddVar) {
        this.a = ddVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
        ((Activity) this.a.a.b).finish();
        EventBus.getDefault().post(new nb(""));
    }
}