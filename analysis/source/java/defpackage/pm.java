package defpackage;

import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class pm {
    String a;
    public String b;
    public String c;
    public String d;
    public int e;
    public String f;
    public String g;
    private String h;

    public pm(String str, String str2, String str3) {
        this.a = str;
        this.g = str2;
        JSONObject jSONObject = new JSONObject(this.g);
        this.b = jSONObject.optString("orderId");
        this.c = jSONObject.optString("packageName");
        this.d = jSONObject.optString("productId");
        jSONObject.optLong("purchaseTime");
        this.e = jSONObject.optInt("purchaseState");
        this.h = jSONObject.optString("developerPayload");
        this.f = jSONObject.optString("token", jSONObject.optString("purchaseToken"));
    }

    public final String toString() {
        return "PurchaseInfo(type:" + this.a + "):" + this.g;
    }
}