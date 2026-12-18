package defpackage;

import android.content.DialogInterface;
import android.content.Intent;
import com.vtcmobile.gamesdk.CreateAccB4RemoveOpenIdAccActivity;
import com.vtcmobile.gamesdk.RemoveOpenIdAccActivity;

/* JADX INFO: loaded from: classes.dex */
final class lp implements DialogInterface.OnClickListener {
    private /* synthetic */ ll a;

    lp(ll llVar) {
        this.a = llVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        switch (i) {
            case -2:
                dialogInterface.dismiss();
                break;
            case -1:
                if (!this.a.F.h.booleanValue()) {
                    try {
                        Intent intent = new Intent(this.a.b, (Class<?>) RemoveOpenIdAccActivity.class);
                        intent.putExtra("com.vtcmobile.gamesdk.user", this.a.F);
                        intent.putExtra("com.vtcmobile.openid.acc.type", nj.FACEBOOK);
                        this.a.startActivity(intent);
                    } catch (Exception e) {
                        return;
                    }
                } else {
                    Intent intent2 = new Intent(this.a.b, (Class<?>) CreateAccB4RemoveOpenIdAccActivity.class);
                    intent2.putExtra("com.vtcmobile.gamesdk.user", this.a.F);
                    intent2.putExtra("com.vtcmobile.openid.acc.type", nj.FACEBOOK);
                    this.a.startActivity(intent2);
                }
                break;
        }
    }
}