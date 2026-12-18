package defpackage;

import android.app.Activity;
import android.widget.Toast;
import com.android.volley.Response;
import com.facebook.login.LoginManager;
import de.greenrobot.event.EventBus;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class jk implements Response.Listener {
    private /* synthetic */ je a;

    jk(je jeVar) {
        this.a = jeVar;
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
            LoginManager.getInstance().logOut();
            if (!z || i != 0) {
                String string = jSONObject.getString("message");
                ms.a("REMOVE_FB", "ERROR", string);
                d.a(this.a.b, string);
            } else {
                ms.a("REMOVE_FB", "SUCCESS", "");
                Toast.makeText(this.a.b, "Hủy kết nối Facebook thành công", 1).show();
                EventBus.getDefault().post(new nb(""));
                ((Activity) this.a.b).finish();
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}