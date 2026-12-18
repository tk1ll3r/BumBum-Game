package defpackage;

import android.content.DialogInterface;
import android.content.Intent;
import android.os.Bundle;
import android.support.v4.content.LocalBroadcastManager;
import com.vtcmobile.gamesdk.common.ScoinAction;
import com.vtcmobile.gamesdk.models.ScoinTransResult;

/* JADX INFO: loaded from: classes.dex */
final class eb implements DialogInterface.OnClickListener {
    private /* synthetic */ dz a;
    private final /* synthetic */ ScoinTransResult b;

    eb(dz dzVar, ScoinTransResult scoinTransResult) {
        this.a = dzVar;
        this.b = scoinTransResult;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
        Intent intent = new Intent(ScoinAction.PAYMENT_SUCCESS_ACTION);
        Bundle bundle = new Bundle();
        bundle.putParcelable("com.vtcmobile.gamesdk.trans.result", this.b);
        intent.putExtras(bundle);
        LocalBroadcastManager.getInstance(this.a.a.b).sendBroadcast(intent);
        this.a.a.getActivity().finish();
    }
}