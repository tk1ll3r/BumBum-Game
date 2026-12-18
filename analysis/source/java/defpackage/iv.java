package defpackage;

import android.app.Activity;
import com.android.volley.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class iv implements Response.Listener {
    private /* synthetic */ it a;

    iv(it itVar) {
        this.a = itVar;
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
                ms.a("REMOVE_OPENID_PHONE", "SUCCESS", "");
                d.b(this.a.b, "Thông báo", "Gỡ tài khoản thành công", new iw(this));
            } else {
                String string = jSONObject.getString("message");
                ms.a("REMOVE_OPENID_PHONE", "ERROR", string);
                d.a(this.a.b, string);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}