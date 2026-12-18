package defpackage;

import android.app.Activity;
import com.android.volley.Response;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class lx implements Response.Listener {
    private /* synthetic */ ll a;
    private final /* synthetic */ Boolean b;

    lx(ll llVar, Boolean bool) {
        this.a = llVar;
        this.b = bool;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        nc ncVarA = nc.a(jSONObject);
        ms.a("CONNECT_GG", "START", "");
        if (ncVarA != null) {
            this.a.e.a(this.a.h, this.a.c.k(), ncVarA.a, ncVarA.d, ncVarA.c, ncVarA.b, this.b, ll.a(this.a, ncVarA.d, this.b), ll.p(this.a));
        }
    }
}