package defpackage;

import android.content.DialogInterface;
import android.content.Intent;
import com.vtcmobile.gamesdk.AdvanceSecurityActivity;

/* JADX INFO: loaded from: classes.dex */
final class lt implements DialogInterface.OnClickListener {
    private /* synthetic */ ll a;

    lt(ll llVar) {
        this.a = llVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        switch (i) {
            case -2:
                dialogInterface.dismiss();
                break;
            case -1:
                Intent intent = new Intent(this.a.b, (Class<?>) AdvanceSecurityActivity.class);
                intent.putExtra("is_foreigner", this.a.F.g);
                intent.putExtra("com.vtcmobile.gamesdk.user", this.a.F);
                this.a.b.startActivity(intent);
                break;
        }
    }
}