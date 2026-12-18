package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import java.util.HashMap;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class aw implements Response.Listener {
    private /* synthetic */ ScoinGameSDK a;

    public aw(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.j.b(this.a.k, jSONObject.toString());
        try {
            if (!this.a.b.isFinishing() && this.a.g != null && this.a.g.isShowing()) {
                this.a.g.dismiss();
            }
        } catch (Exception e) {
        }
        if (TextUtils.isEmpty(jSONObject.toString())) {
            return;
        }
        pp.a(jSONObject.toString(), this.a.b.getPackageName(), "config.sdk");
        ms.a("GET_CONFIG", "SUCCESS", "");
        this.a.i = al.a(jSONObject);
        this.a.a(this.a.c);
        this.a.b(this.a.d);
        if (TextUtils.equals("b41f9e5a37b3ec9a021382b36946dbec", this.a.c)) {
            ScoinGameSDK.a(this.a, false);
        } else {
            ScoinGameSDK.a(this.a, this.a.i.f);
        }
        this.a.f.a(this.a.i.g);
        if (this.a.i.a) {
            this.a.e.c(ScoinGameSDK.o(this.a), ScoinGameSDK.p(this.a));
        }
        if (this.a.o) {
            this.a.c();
        }
        if (this.a.f == null || this.a.f.s() || TextUtils.isEmpty(this.a.f.r())) {
            return;
        }
        this.a.j.b("Referrer", this.a.f.r());
        try {
            String[] strArrSplit = this.a.f.r().split("&");
            HashMap map = new HashMap();
            for (String str : strArrSplit) {
                String[] strArrSplit2 = str.split("=");
                map.put(strArrSplit2[0], strArrSplit2[1]);
            }
            if (TextUtils.equals((String) map.get("utm_campaign"), "Scoin")) {
                this.a.e.c(this.a.f.r(), ScoinGameSDK.s(this.a), ScoinGameSDK.t(this.a));
            }
        } catch (Exception e2) {
        }
    }
}