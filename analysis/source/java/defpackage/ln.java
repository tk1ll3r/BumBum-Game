package defpackage;

import com.facebook.GraphRequest;
import com.facebook.GraphResponse;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class ln implements GraphRequest.GraphJSONObjectCallback {
    private /* synthetic */ lm a;

    ln(lm lmVar) {
        this.a = lmVar;
    }

    @Override // com.facebook.GraphRequest.GraphJSONObjectCallback
    public final void onCompleted(JSONObject jSONObject, GraphResponse graphResponse) {
        try {
            this.a.a.e.a(this.a.a.h, this.a.a.c.k(), jSONObject.optString("id"), jSONObject.optString("email"), jSONObject.optString("name"), jSONObject.optString("name"), jSONObject.optString("gender"), jSONObject.optString("token_for_business"), (Boolean) false, ll.c(this.a.a), ll.d(this.a.a));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}