package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.ScoinTransResult;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class dz implements Response.Listener {
    private /* synthetic */ dr a;

    dz(dr drVar) {
        this.a = drVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (!((Activity) this.a.b).isFinishing() && this.a.f != null && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (z && i == 0) {
                if (TextUtils.isEmpty(this.a.c.t())) {
                    new ea(this).execute(new Void[0]);
                } else {
                    this.a.e.h(this.a.c.d(), this.a.c.e(), this.a.c.t(), "fb_mobile_purchase", "1", dr.h(this.a), dr.i(this.a));
                }
                ms.a("PAYMENT_CARD", "SUCCESS", "");
                ScoinTransResult scoinTransResultDeserialize = ScoinTransResult.deserialize(jSONObject);
                if (scoinTransResultDeserialize != null) {
                    String string = jSONObject.has("message") ? jSONObject.getString("message") : "";
                    if (TextUtils.isEmpty(string)) {
                        return;
                    }
                    d.b(this.a.b, this.a.b.getResources().getString(R.string.congrats), string, new eb(this, scoinTransResultDeserialize));
                    return;
                }
                return;
            }
            if (i != -2) {
                String string2 = jSONObject.getString("message");
                ms.a("PAYMENT_CARD", "ERROR", string2);
                d.a(this.a.b, string2);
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