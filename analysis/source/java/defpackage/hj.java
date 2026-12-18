package defpackage;

import com.facebook.GraphRequest;
import com.facebook.GraphResponse;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class hj implements GraphRequest.GraphJSONObjectCallback {
    private /* synthetic */ hi a;

    hj(hi hiVar) {
        this.a = hiVar;
    }

    @Override // com.facebook.GraphRequest.GraphJSONObjectCallback
    public final void onCompleted(JSONObject jSONObject, GraphResponse graphResponse) {
        try {
            this.a.a.e.a(this.a.a.h, jSONObject.optString("id"), jSONObject.optString("email"), jSONObject.optString("name"), jSONObject.optString("name"), jSONObject.optString("gender"), jSONObject.optString("token_for_business"), hh.d(this.a.a), hh.e(this.a.a));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}