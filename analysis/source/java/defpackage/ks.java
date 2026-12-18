package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class ks implements Response.Listener {
    private /* synthetic */ kr a;

    ks(kr krVar) {
        this.a = krVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        try {
            int i = jSONObject.getInt("error_code");
            if (jSONObject.getBoolean("status") && i == 0) {
                ms.a("UPDATE_PW", "SUCCESS", "");
                d.b(this.a.b, "Thông báo", "Chúc mừng bạn đã cập nhật mật khẩu thành công ", new kt(this));
                return;
            }
            if (i != -2) {
                String string = jSONObject.getString("message");
                ms.a("UPDATE_PW", "ERROR", string);
                d.a(this.a.b, string);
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