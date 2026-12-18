package defpackage;

import android.accounts.Account;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.widget.Toast;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class md implements DialogInterface.OnClickListener {
    final /* synthetic */ ll a;

    md(ll llVar) {
        this.a = llVar;
    }

    @Override // android.content.DialogInterface.OnClickListener
    public final void onClick(DialogInterface dialogInterface, int i) {
        switch (i) {
            case -1:
                if (pp.b((Activity) this.a.getActivity())) {
                    ms.a("LOGIN_GG", "START", "");
                    Account[] accountArrA = pp.a(this.a.E);
                    String[] strArrA = pp.a(accountArrA);
                    AlertDialog.Builder builder = new AlertDialog.Builder(this.a.b);
                    builder.setTitle(this.a.b.getString(R.string.title_gg_dialog));
                    builder.setItems(strArrA, new me(this, accountArrA));
                    builder.show();
                }
                break;
            default:
                dialogInterface.dismiss();
                Toast.makeText(this.a.b, "Không thể đăng nhập khi không được cấp quyền", 0).show();
                break;
        }
    }
}