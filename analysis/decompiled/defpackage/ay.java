package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.vtcmobile.gamesdk.core.ScoinGameSDK;
import java.util.ArrayList;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class ay implements Response.ErrorListener {
    private /* synthetic */ ScoinGameSDK a;

    public ay(ScoinGameSDK scoinGameSDK) {
        this.a = scoinGameSDK;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) throws Throwable {
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("GET_CONFIG", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("GET_CONFIG", "CONNECTION_ERROR", "");
        }
        try {
            if (!this.a.b.isFinishing() && this.a.g != null && this.a.g.isShowing()) {
                this.a.g.dismiss();
            }
            String strA = pp.a(this.a.b.getPackageName(), "config.sdk");
            if (TextUtils.isEmpty(strA)) {
                this.a.i = new al();
                ArrayList arrayList = new ArrayList();
                arrayList.add("LOGIN_SCOIN");
                arrayList.add("LOGIN_FAST");
                arrayList.add("LOGIN_GG");
                arrayList.add("LOGIN_FB");
                this.a.i.b = arrayList;
                this.a.a(this.a.c);
                this.a.b(this.a.d);
                if (!this.a.o) {
                    return;
                }
                this.a.c();
                return;
            }
            JSONObject jSONObject = new JSONObject(strA);
            this.a.i = al.a(jSONObject);
            this.a.a(this.a.c);
            this.a.b(this.a.d);
            if (this.a.i.a) {
                this.a.e.c(ScoinGameSDK.o(this.a), ScoinGameSDK.p(this.a));
            }
            if (!this.a.o) {
                return;
            }
            this.a.c();
        } catch (Exception e) {
        }
    }
}