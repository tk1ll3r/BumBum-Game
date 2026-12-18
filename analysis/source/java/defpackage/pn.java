package defpackage;

import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class pn {
    String a;
    public String b;
    private String c;

    public pn(String str, String str2) {
        this.c = str2;
        JSONObject jSONObject = new JSONObject(this.c);
        this.a = jSONObject.optString("productId");
        jSONObject.optString("type");
        this.b = jSONObject.optString("price");
        jSONObject.optString("title");
        jSONObject.optString("description");
    }

    public final String toString() {
        return "SkuDetails:" + this.c;
    }
}