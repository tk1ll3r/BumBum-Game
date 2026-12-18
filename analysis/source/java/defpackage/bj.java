package defpackage;

import android.content.DialogInterface;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class bj implements DialogInterface.OnClickListener {
    private /* synthetic */ ScoinGameSDK a;

    public bj(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        switch (i) {
            case -1:
                if (ScoinGameSDK.verifyStoragePermissions(this.a.b)) {
                    ScoinGameSDK scoinGameSDK = this.a;
                    ScoinGameSDK.f(this.a);
                    scoinGameSDK.b();
                }
                break;
            default:
                dialogInterface.dismiss();
                this.a.b.finish();
                break;
        }
    }
}