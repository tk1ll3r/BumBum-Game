package defpackage;

import android.app.Activity;
import android.widget.Toast;
import com.android.volley.Response;
import de.greenrobot.event.EventBus;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class eg implements Response.Listener {
    private /* synthetic */ ef a;

    eg(ef efVar) {
        this.a = efVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.C, jSONObject.toString());
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        try {
            if (jSONObject.getInt("Status") <= 0) {
                ms.a("SUBMIT_ISSUE", "ERROR", "");
                Toast.makeText(this.a.b, "Có lỗi xảy ra. Vui lòng thử lại !", 1).show();
            } else {
                ms.a("SUBMIT_ISSUE", "SUCCESS", "");
                Toast.makeText(this.a.b, "Gửi yêu cầu thành công !", 1).show();
                EventBus.getDefault().post(new na(""));
                ((Activity) this.a.b).finish();
            }
        } catch (Exception e) {
        }
    }
}