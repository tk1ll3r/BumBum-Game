package defpackage;

import com.android.volley.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class w implements Response.Listener {
    private /* synthetic */ t a;
    private final /* synthetic */ om b;

    w(t tVar, om omVar) {
        this.a = tVar;
        this.b = omVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        try {
            if (((JSONObject) obj).getInt("Status") > 0) {
                t tVar = this.a;
                om omVar = this.b;
                if (tVar.a == null || tVar.a.size() <= 0) {
                    return;
                }
                tVar.a.remove(omVar);
                tVar.notifyDataSetChanged();
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}