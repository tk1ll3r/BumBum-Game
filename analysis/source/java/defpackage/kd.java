package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.ScoinTransResult;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class kd implements Response.Listener {
    private /* synthetic */ kc a;
    private final /* synthetic */ String b;
    private final /* synthetic */ String c;

    kd(kc kcVar, String str, String str2) {
        this.a = kcVar;
        this.b = str;
        this.c = str2;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        this.a.k.setEnabled(true);
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (z && i == 0) {
                ms.a("PAYMENT_SCOIN", "SUCCESS", "");
                ScoinTransResult scoinTransResultDeserialize = ScoinTransResult.deserialize(jSONObject);
                if (scoinTransResultDeserialize != null) {
                    d.b(this.a.b, this.a.b.getResources().getString(R.string.congrats), String.format(this.a.b.getResources().getString(R.string.scoin_payment_success), String.valueOf(scoinTransResultDeserialize.amount), this.b, this.c), new ke(this, scoinTransResultDeserialize));
                }
            } else if (i == -2) {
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
            } else {
                String string = jSONObject.getString("message");
                ms.a("PAYMENT_SCOIN", "ERROR", string);
                d.a(this.a.b, string);
            }
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}