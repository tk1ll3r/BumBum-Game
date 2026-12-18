package defpackage;

import android.app.Activity;
import android.text.TextUtils;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.ScoinSession;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class ij implements Response.Listener {
    private /* synthetic */ ii a;

    ij(ii iiVar) {
        this.a = iiVar;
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
            int i2 = jSONObject.has("first_login") ? jSONObject.getInt("first_login") : 0;
            if (!z || i != 0) {
                String string = jSONObject.getString("message");
                ms.a("REGISTER", "ERROR", string);
                d.b(this.a.b, this.a.b.getResources().getString(R.string.title_register_err), string, new il(this));
                return;
            }
            ms.a("REGISTER", "SUCCESS", "");
            ScoinSession scoinSessionA = ScoinSession.a(jSONObject);
            this.a.c.a(scoinSessionA);
            if (TextUtils.isEmpty(this.a.c.t())) {
                new ik(this).execute(new Void[0]);
            } else {
                this.a.e.h(this.a.c.d(), this.a.c.e(), this.a.c.t(), "fb_mobile_complete_registration", "0", ii.a(this.a), ii.b(this.a));
            }
            ii.a(this.a, scoinSessionA.userName, scoinSessionA.userId);
            if (i2 == 1) {
                ii.a(this.a, scoinSessionA);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}