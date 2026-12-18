package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.support.v4.app.FragmentTransaction;
import android.support.v4.content.LocalBroadcastManager;
import android.text.TextUtils;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.common.ScoinAction;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class cv implements Response.Listener {
    private /* synthetic */ cu a;

    cv(cu cuVar) {
        this.a = cuVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (!((Activity) this.a.b).isFinishing() && this.a.f != null && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        try {
            int i = jSONObject.getInt("error_code");
            if (jSONObject.getBoolean("status") && i == 0) {
                ms.a("GET_OTP", "SUCCESS", "");
                if (this.a.getFragmentManager().findFragmentByTag("add_phone_native") == null) {
                    cx cxVar = new cx();
                    FragmentTransaction fragmentTransactionBeginTransaction = this.a.getFragmentManager().beginTransaction();
                    this.a.q.putString("com.vtcmobile.gamesdk.user_phone", this.a.l.getText().toString());
                    cxVar.setArguments(this.a.q);
                    fragmentTransactionBeginTransaction.replace(R.id.container, cxVar, "add_phone_native");
                    fragmentTransactionBeginTransaction.addToBackStack(null);
                    fragmentTransactionBeginTransaction.commit();
                    return;
                }
                return;
            }
            if (i == -2) {
                try {
                    al alVarA = al.a(new JSONObject(pp.a(this.a.b.getPackageName(), "config.sdk")));
                    Intent intent = new Intent(this.a.b, (Class<?>) AuthenActivity.class);
                    Bundle bundle = new Bundle();
                    bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) alVarA.b);
                    intent.putExtras(bundle);
                    this.a.b.startActivity(intent);
                    return;
                } catch (Exception e) {
                    e.printStackTrace();
                    return;
                }
            }
            String string = jSONObject.getString("message");
            if (!TextUtils.equals("Số điện thoại đã tồn tại", string) || this.a.p != oq.LOGIN) {
                ms.a("GET_OTP", "ERROR", string);
                d.a(this.a.b, string);
                return;
            }
            Intent intent2 = new Intent(ScoinAction.LOGIN_SUCCESS_ACTION);
            Bundle bundle2 = new Bundle();
            bundle2.putParcelable("com.vtcmobile.gamesdk.user", this.a.n);
            intent2.putExtras(bundle2);
            LocalBroadcastManager.getInstance(this.a.b).sendBroadcast(intent2);
            this.a.getActivity().finish();
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}