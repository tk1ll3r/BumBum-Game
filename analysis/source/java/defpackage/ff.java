package defpackage;

import android.app.Activity;
import android.os.Bundle;
import android.support.v4.app.FragmentTransaction;
import android.text.TextUtils;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.R;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class ff implements Response.Listener {
    private /* synthetic */ fe a;

    ff(fe feVar) {
        this.a = feVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (!z || i != 0) {
                ms.a("CHECK_USER_INFO", "ERROR", "Không tồn tại user");
                d.a(this.a.b, "Tài khoản không tồn tại. Vui lòng kiểm tra lại !");
                return;
            }
            ms.a("CHECK_USER_INFO", "SUCCESS", "");
            ok okVarA = ok.a(jSONObject);
            if (TextUtils.isEmpty(okVarA.a)) {
                return;
            }
            if (TextUtils.isEmpty(okVarA.c)) {
                d.a(this.a.b, "Tài khoản chưa liên kết số điện thoại !");
                return;
            }
            if (TextUtils.equals(okVarA.a, this.a.l.getText().toString())) {
                if (okVarA.g.booleanValue()) {
                    if (this.a.getFragmentManager().findFragmentByTag("forgot_pw_foreigner") == null) {
                        ex exVar = new ex();
                        FragmentTransaction fragmentTransactionBeginTransaction = this.a.getFragmentManager().beginTransaction();
                        fragmentTransactionBeginTransaction.replace(R.id.container, exVar, "forgot_pw_foreigner");
                        fragmentTransactionBeginTransaction.addToBackStack(null);
                        Bundle bundle = new Bundle();
                        bundle.putString("com.vtcmobile.gamesdk.user_phone", okVarA.c);
                        bundle.putString("com.vtcmobile.gamesdk.user_name", this.a.l.getText().toString());
                        exVar.setArguments(bundle);
                        fragmentTransactionBeginTransaction.commit();
                        return;
                    }
                    return;
                }
                if (this.a.getFragmentManager().findFragmentByTag("forgot_pw_local") == null) {
                    fh fhVar = new fh();
                    FragmentTransaction fragmentTransactionBeginTransaction2 = this.a.getFragmentManager().beginTransaction();
                    fragmentTransactionBeginTransaction2.replace(R.id.container, fhVar, "forgot_pw_local");
                    fragmentTransactionBeginTransaction2.addToBackStack(null);
                    Bundle bundle2 = new Bundle();
                    bundle2.putString("com.vtcmobile.gamesdk.user_phone", okVarA.c);
                    bundle2.putString("com.vtcmobile.gamesdk.user_name", this.a.l.getText().toString());
                    fhVar.setArguments(bundle2);
                    fragmentTransactionBeginTransaction2.commit();
                }
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}