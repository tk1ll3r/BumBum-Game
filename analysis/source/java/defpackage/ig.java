package defpackage;

import android.app.Activity;
import com.android.volley.Response;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class ig implements Response.Listener {
    private /* synthetic */ Cif a;

    ig(Cif cif) {
        this.a = cif;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        pp.a(jSONObject.toString(), this.a.b.getPackageName(), "config.sdk");
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        this.a.p = al.a(jSONObject);
        if (this.a.p != null) {
            this.a.j = this.a.p.c;
            this.a.i = this.a.p.d;
            if (this.a.i != null) {
                if (this.a.i.size() != 1) {
                    Cif.c(this.a);
                } else {
                    Cif.a(this.a, ((ob) this.a.i.get(0)).a);
                }
            }
        }
    }
}