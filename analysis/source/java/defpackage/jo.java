package defpackage;

import android.app.Activity;
import android.widget.Toast;
import com.android.volley.Response;
import de.greenrobot.event.EventBus;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class jo implements Response.Listener {
    private /* synthetic */ je a;
    private final /* synthetic */ Boolean b;

    jo(je jeVar, Boolean bool) {
        this.a = jeVar;
        this.b = bool;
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
            if (!z || i != 0) {
                String string = jSONObject.getString("message");
                if (this.b.booleanValue()) {
                    ms.a("REMOVE_GG", "ERROR", string);
                } else {
                    ms.a("CONNECT_GG", "ERROR", string);
                }
                d.a(this.a.b, string);
                return;
            }
            if (this.b.booleanValue()) {
                ms.a("REMOVE_GG", "SUCCESS", "");
                Toast.makeText(this.a.b, "Hủy kết nối Google thành công", 1).show();
                EventBus.getDefault().post(new nb(""));
                ((Activity) this.a.b).finish();
                return;
            }
            ms.a("CONNECT_GG", "SUCCESS", "");
            Toast.makeText(this.a.b, "Kết nối tài khoản Google thành công", 1).show();
            EventBus.getDefault().post(new nb(""));
            ((Activity) this.a.b).finish();
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}