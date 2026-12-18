package defpackage;

import android.app.Activity;
import com.android.volley.Response;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class ge implements Response.Listener {
    private /* synthetic */ fy a;

    ge(fy fyVar) {
        this.a = fyVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        nc ncVarA = nc.a(jSONObject);
        if (ncVarA != null) {
            this.a.e.a(this.a.h, ncVarA.a, ncVarA.d, ncVarA.c, ncVarA.b, fy.e(this.a), fy.f(this.a));
            ms.a("LOGIN_GG", "START", "");
        }
    }
}