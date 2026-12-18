package defpackage;

import com.facebook.GraphRequest;
import com.facebook.GraphResponse;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class jg implements GraphRequest.GraphJSONObjectCallback {
    private /* synthetic */ jf a;

    jg(jf jfVar) {
        this.a = jfVar;
    }

    @Override // com.facebook.GraphRequest.GraphJSONObjectCallback
    public final void onCompleted(JSONObject jSONObject, GraphResponse graphResponse) {
        try {
            this.a.a.e.a(this.a.a.h, this.a.a.c.k(), jSONObject.optString("id"), jSONObject.optString("email"), jSONObject.optString("name"), jSONObject.optString("name"), jSONObject.optString("gender"), jSONObject.optString("token_for_business"), (Boolean) true, je.c(this.a.a), je.d(this.a.a));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}