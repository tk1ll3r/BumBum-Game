package defpackage;

import android.app.Activity;
import com.android.volley.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class ez implements Response.Listener {
    private /* synthetic */ ex a;

    ez(ex exVar) {
        this.a = exVar;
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
                ms.a("FORGOT_PW", "SUCCESS", "");
                d.b(this.a.b, "Thông báo", "Chúc mừng bạn lấy lại mật khẩu thành công", new fa(this));
            } else {
                String string = jSONObject.getString("message");
                ms.a("FORGOT_PW", "ERROR", string);
                d.a(this.a.b, string);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}