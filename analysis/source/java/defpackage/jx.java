package defpackage;

import android.content.DialogInterface;
import android.content.Intent;
import android.os.Bundle;
import android.support.v4.content.LocalBroadcastManager;
import com.vtcmobile.gamesdk.models.ScoinTransResult;

/* JADX INFO: loaded from: classes.dex */
final class jx implements DialogInterface.OnClickListener {
    private /* synthetic */ jv a;
    private final /* synthetic */ ScoinTransResult b;

    jx(jv jvVar, ScoinTransResult scoinTransResult) {
        this.a = jvVar;
        this.b = scoinTransResult;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
        Intent intent = new Intent("com.scoin.payment.success");
        Bundle bundle = new Bundle();
        bundle.putParcelable("com.vtcmobile.gamesdk.trans.result", this.b);
        intent.putExtras(bundle);
        LocalBroadcastManager.getInstance(this.a.a.b).sendBroadcast(intent);
        this.a.a.getActivity().finish();
    }
}