package defpackage;

import com.facebook.share.internal.ShareConstants;
import java.io.Serializable;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class oj implements Serializable {
    private static final long serialVersionUID = -7100502102587226750L;
    public String a;
    public String b;

    public static oj a(JSONObject jSONObject) {
        oj ojVar = new oj();
        try {
            jSONObject.getString("version");
            jSONObject.getString("change_log");
            ojVar.a = jSONObject.getString(ShareConstants.MEDIA_TYPE);
            ojVar.b = jSONObject.getString("install_url");
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return ojVar;
    }
}