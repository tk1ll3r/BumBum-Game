package defpackage;

import android.app.Activity;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.ScoinTransResult;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class fv implements Response.Listener {
    private /* synthetic */ fl a;
    private final /* synthetic */ String b;
    private final /* synthetic */ String c;

    fv(fl flVar, String str, String str2) {
        this.a = flVar;
        this.b = str;
        this.c = str2;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.a(this.a.h, jSONObject.toString());
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (!z || i != 0) {
                String string = jSONObject.getString("message");
                d.a(this.a.b, string);
                ms.a("INAPP_LOG", "ERROR", string);
            } else {
                ms.a("INAPP_LOG", "SUCCESS", "");
                ScoinTransResult scoinTransResultDeserialize = ScoinTransResult.deserialize(jSONObject);
                if (scoinTransResultDeserialize != null) {
                    d.b(this.a.b, this.a.b.getResources().getString(R.string.congrats), String.format(this.a.b.getResources().getString(R.string.card_payment_success), String.valueOf(scoinTransResultDeserialize.amount), this.b, this.c), new fw(this, scoinTransResultDeserialize));
                }
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}