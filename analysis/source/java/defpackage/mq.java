package defpackage;

import android.app.Activity;
import android.content.Intent;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.PaymentActivity;
import com.vtcmobile.gamesdk.UserInfoActivity;
import com.vtcmobile.gamesdk.models.ScoinSession;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class mq implements Response.Listener {
    private /* synthetic */ mp a;

    mq(mp mpVar) {
        this.a = mpVar;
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
                ms.a("CREATE_USERNAME", "ERROR", string);
                d.a(this.a.b, string);
                return;
            }
            ScoinSession scoinSessionA = ScoinSession.a(jSONObject);
            if (scoinSessionA != null) {
                this.a.c.a(scoinSessionA);
                ms.a("CREATE_USERNAME", "SUCCESS", "");
                this.a.getActivity().finish();
                int i2 = this.a.getArguments().getInt("com.vtcmobile.gamesdk.acc.type");
                if (i2 == ov.b) {
                    this.a.b.startActivity(new Intent(this.a.b, (Class<?>) UserInfoActivity.class));
                } else if (i2 == ov.c) {
                    Intent intent = new Intent(this.a.b, (Class<?>) PaymentActivity.class);
                    intent.putExtras(this.a.getArguments());
                    this.a.b.startActivity(intent);
                }
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}