package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.SpannableString;
import android.text.style.ForegroundColorSpan;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.R;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class kg implements Response.Listener {
    private /* synthetic */ kc a;

    kg(kc kcVar) {
        this.a = kcVar;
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
            if (z && i == 0) {
                ms.a("GET_USER_BALANCE", "SUCCESS", "");
                JSONObject jSONObject2 = jSONObject.getJSONObject("data");
                if (jSONObject2.has("TotalScoin")) {
                    String strA = pp.a(Double.valueOf(jSONObject2.getString("TotalScoin")).doubleValue());
                    SpannableString spannableString = new SpannableString(String.format(this.a.o.getString(R.string.tv_acc_balance), strA));
                    spannableString.setSpan(new ForegroundColorSpan(-11550231), 17, strA.length() + 17, 33);
                    this.a.i.setText(spannableString);
                    return;
                }
                return;
            }
            if (i != -2) {
                ms.a("GET_USER_BALANCE", "ERROR", jSONObject.getString("message"));
                return;
            }
            try {
                al alVarA = al.a(new JSONObject(pp.a(this.a.b.getPackageName(), "config.sdk")));
                Intent intent = new Intent(this.a.b, (Class<?>) AuthenActivity.class);
                Bundle bundle = new Bundle();
                bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) alVarA.b);
                intent.putExtras(bundle);
                this.a.b.startActivity(intent);
            } catch (Exception e) {
                e.printStackTrace();
            }
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}