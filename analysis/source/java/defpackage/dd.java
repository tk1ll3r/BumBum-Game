package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.widget.Toast;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class dd implements Response.Listener {
    private /* synthetic */ db a;

    dd(db dbVar) {
        this.a = dbVar;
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
                if (TextUtils.equals(this.a.u, "unlock")) {
                    ms.a("UNLOCK_ACCOUNT_FOREIGNER", "SUCCESS", "");
                    d.b(this.a.b, "Thông báo", "Chúc mừng bạn đã mở khóa cập nhật thông tin thành công", new de(this));
                    return;
                } else {
                    if (TextUtils.equals(this.a.u, "lock")) {
                        ms.a("LOCK_ACCOUNT_FOREIGNER", "SUCCESS", "");
                        d.b(this.a.b, "Thông báo", "Chúc mừng bạn đã khóa cập nhật thông tin thành công", new df(this));
                        return;
                    }
                    return;
                }
            }
            if (i != -2) {
                String string = jSONObject.getString("message");
                ms.a("LOCK_ACCOUNT_FOREIGNER", "ERROR", string);
                Toast.makeText(this.a.b, string, 1).show();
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