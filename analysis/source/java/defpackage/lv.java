package defpackage;

import android.app.Activity;
import android.widget.Toast;
import com.android.volley.Response;
import com.facebook.login.LoginManager;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class lv implements Response.Listener {
    private /* synthetic */ ll a;

    lv(ll llVar) {
        this.a = llVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        LoginManager.getInstance().logOut();
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (z && i == 0) {
                ms.a("CONNECT_FB", "SUCCESS", "");
                Toast.makeText(this.a.b, "Kết nối tài khoản Facebook thành công", 1).show();
                this.a.c();
            } else {
                String string = jSONObject.getString("message");
                ms.a("CONNECT_GG", "ERROR", string);
                d.a(this.a.b, string);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}