package defpackage;

import android.content.DialogInterface;
import android.os.Bundle;
import android.support.v4.app.FragmentTransaction;
import com.vtcmobile.gamesdk.R;
import java.util.ArrayList;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class fj implements DialogInterface.OnClickListener {
    private /* synthetic */ fi a;

    fj(fi fiVar) {
        this.a = fiVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        dialogInterface.dismiss();
        try {
            al alVarA = al.a(new JSONObject(pp.a(this.a.a.b.getPackageName(), "config.sdk")));
            Bundle bundle = new Bundle();
            bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) alVarA.b);
            hh hhVar = new hh();
            FragmentTransaction fragmentTransactionBeginTransaction = this.a.a.getFragmentManager().beginTransaction();
            fragmentTransactionBeginTransaction.replace(R.id.container, hhVar);
            fragmentTransactionBeginTransaction.addToBackStack(null);
            hhVar.setArguments(bundle);
            fragmentTransactionBeginTransaction.commit();
        } catch (Exception e) {
        }
    }
}