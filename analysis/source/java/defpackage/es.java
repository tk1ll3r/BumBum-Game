package defpackage;

import android.app.Activity;
import android.content.Intent;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.RemoveOpenIdAccActivity;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class es implements Response.Listener {
    private /* synthetic */ er a;

    es(er erVar) {
        this.a = erVar;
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
                ms.a("CREATE_ACCOUNT_OPENID", "ERROR", string);
                d.a(this.a.b, string);
            } else {
                Intent intent = new Intent(this.a.b, (Class<?>) RemoveOpenIdAccActivity.class);
                this.a.s.putString("com.vtcmobile.gamesdk.user.name.temp", this.a.i.getText().toString().trim());
                intent.putExtras(this.a.s);
                this.a.startActivity(intent);
                ((Activity) this.a.b).finish();
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}