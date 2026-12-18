package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.support.v4.content.LocalBroadcastManager;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.R;
import com.vtcmobile.gamesdk.models.ScoinSession;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class gb implements Response.Listener {
    private /* synthetic */ fy a;

    gb(fy fyVar) {
        this.a = fyVar;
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
                ms.a("LOGIN", "ERROR", string);
                d.b(this.a.b, this.a.b.getResources().getString(R.string.title_login_err), string, new gc(this));
                return;
            }
            ms.a("LOGIN", "SUCCESS", "");
            ScoinSession scoinSessionA = ScoinSession.a(jSONObject);
            if (scoinSessionA != null) {
                this.a.c.a(scoinSessionA);
                this.a.c.a(this.a.c.m() + 1);
                fy.a(this.a, scoinSessionA.userName, scoinSessionA.userId);
                if (this.a.c.m() % ov.f == 0 && scoinSessionA.accountType == 0) {
                    this.a.a("", false);
                    this.a.e.a(this.a.h, this.a.c.k(), fy.a(this.a, scoinSessionA), fy.b(this.a, scoinSessionA));
                    return;
                }
                Intent intent = new Intent("com.scoin.login.success");
                Bundle bundle = new Bundle();
                bundle.putParcelable("com.vtcmobile.gamesdk.user", scoinSessionA);
                intent.putExtras(bundle);
                LocalBroadcastManager.getInstance(this.a.b).sendBroadcast(intent);
                if (this.a.b == null || ((Activity) this.a.b).isFinishing()) {
                    return;
                }
                ((Activity) this.a.b).finish();
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}