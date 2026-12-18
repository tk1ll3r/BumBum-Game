package defpackage;

import android.R;
import android.app.Activity;
import com.android.volley.Response;
import com.android.volley.toolbox.ImageRequest;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class mi implements Response.Listener {
    final /* synthetic */ ll a;

    mi(ll llVar) {
        this.a = llVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        ms.a("UPLOAD_AVATAR", "SUCCESS", "");
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (z && i == 0) {
                String string = jSONObject.getString("message");
                this.a.c.f(string);
                this.a.r.setImageResource(R.color.transparent);
                this.a.r.setImageBitmap(null);
                mx.a().add(new ImageRequest(string, new mj(this), 0, 0, null, new mk(this)));
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}