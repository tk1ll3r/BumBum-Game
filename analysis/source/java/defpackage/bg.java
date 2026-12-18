package defpackage;

import android.content.ActivityNotFoundException;
import android.content.DialogInterface;
import android.content.Intent;
import android.net.Uri;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;

/* JADX INFO: loaded from: classes.dex */
public final class bg implements DialogInterface.OnClickListener {
    private /* synthetic */ ScoinGameSDK a;
    private final /* synthetic */ oj b;

    public bg(ScoinGameSDK scoinGameSDK, oj ojVar) {
        this.a = scoinGameSDK;
        this.b = ojVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        String str = this.b.b;
        if (str.startsWith("market") || str.contains("play.google.com")) {
            try {
                this.a.b.startActivity(new Intent("android.intent.action.VIEW", Uri.parse(str)));
                return;
            } catch (ActivityNotFoundException e) {
                e.printStackTrace();
                return;
            }
        }
        ak akVar = new ak(this.a.b);
        akVar.a = this.a;
        akVar.execute(str);
    }
}