package defpackage;

import android.text.TextUtils;
import com.facebook.share.internal.ShareConstants;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class al {
    boolean a;
    public List b;
    public nw c;
    public List d;
    public String e;
    boolean f;
    boolean g;

    public static al a(JSONObject jSONObject) {
        al alVar = new al();
        try {
            if (jSONObject.has(ShareConstants.WEB_DIALOG_PARAM_DATA)) {
                jSONObject = jSONObject.getJSONObject(ShareConstants.WEB_DIALOG_PARAM_DATA);
            }
            if (jSONObject.has("checkUpdate")) {
                alVar.a = jSONObject.getBoolean("checkUpdate");
            }
            if (jSONObject.has("rating")) {
                jSONObject.getString("rating");
            }
            if (jSONObject.has("reminder")) {
                jSONObject.getString("reminder");
            }
            if (jSONObject.has("btnprofile")) {
                if (!TextUtils.equals("hide", jSONObject.getString("btnprofile"))) {
                    if (TextUtils.equals("show", jSONObject.getString("btnprofile"))) {
                        alVar.f = true;
                    }
                } else {
                    alVar.f = false;
                }
            }
            if (jSONObject.has("app_status")) {
                alVar.e = jSONObject.getString("app_status");
                if (TextUtils.equals("InReview", jSONObject.getString("app_status"))) {
                    alVar.f = false;
                }
            }
            if (jSONObject.has("showLog")) {
                alVar.g = jSONObject.getBoolean("showLog");
            }
            if (jSONObject.has("loginMethods")) {
                JSONArray jSONArray = jSONObject.getJSONArray("loginMethods");
                ArrayList arrayList = new ArrayList();
                int length = jSONArray.length();
                for (int i = 0; i < length; i++) {
                    arrayList.add(jSONArray.getString(i));
                }
                alVar.b = arrayList;
            }
            if (jSONObject.has("gameCurrency")) {
                JSONObject jSONObject2 = jSONObject.getJSONObject("gameCurrency");
                nw nwVar = new nw();
                nwVar.b = jSONObject2.optString(ShareConstants.WEB_DIALOG_PARAM_DATA);
                nwVar.a = jSONObject2.optString(ShareConstants.MEDIA_TYPE);
                alVar.c = nwVar;
            }
            if (jSONObject.has("paymentMethods")) {
                JSONArray jSONArray2 = jSONObject.getJSONArray("paymentMethods");
                ArrayList arrayList2 = new ArrayList();
                int length2 = jSONArray2.length();
                for (int i2 = 0; i2 < length2; i2++) {
                    JSONObject jSONObject3 = jSONArray2.getJSONObject(i2);
                    ob obVar = new ob();
                    obVar.a = jSONObject3.optString("method");
                    if (jSONObject3.has("notice")) {
                        obVar.b = jSONObject3.getString("notice");
                    }
                    if (jSONObject3.has("options")) {
                        JSONArray jSONArray3 = jSONObject3.getJSONArray("options");
                        ArrayList arrayList3 = new ArrayList();
                        for (int i3 = 0; i3 < jSONArray3.length(); i3++) {
                            od odVar = new od();
                            JSONObject jSONObject4 = jSONArray3.getJSONObject(i3);
                            JSONArray jSONArrayOptJSONArray = jSONObject4.optJSONArray("amounts");
                            ArrayList arrayList4 = new ArrayList();
                            for (int i4 = 0; i4 < jSONArrayOptJSONArray.length(); i4++) {
                                JSONObject jSONObject5 = jSONArrayOptJSONArray.getJSONObject(i4);
                                ny nyVar = new ny();
                                nyVar.a = jSONObject5.optDouble("amount");
                                nyVar.b = jSONObject5.optDouble("gameCurrency");
                                if (jSONObject5.has("promotion")) {
                                    nyVar.c = jSONObject5.getDouble("promotion");
                                }
                                arrayList4.add(nyVar);
                            }
                            odVar.b = arrayList4;
                            if (TextUtils.isEmpty("")) {
                                odVar.a = jSONObject4.optString("currency");
                            } else {
                                odVar.a = "";
                            }
                            arrayList3.add(odVar);
                        }
                        obVar.c = arrayList3;
                    }
                    if (jSONObject3.has("items")) {
                        JSONArray jSONArray4 = jSONObject3.getJSONArray("items");
                        ArrayList arrayList5 = new ArrayList();
                        for (int i5 = 0; i5 < jSONArray4.length(); i5++) {
                            JSONObject jSONObject6 = jSONArray4.getJSONObject(i5);
                            ne neVar = new ne();
                            neVar.a = jSONObject6.optString("productid");
                            neVar.b = jSONObject6.optString("price");
                            neVar.c = jSONObject6.optDouble("gameCurrency");
                            if (jSONObject6.has("promotion")) {
                                neVar.d = jSONObject6.getDouble("promotion");
                            }
                            arrayList5.add(neVar);
                        }
                        obVar.d = arrayList5;
                    }
                    arrayList2.add(obVar);
                }
                alVar.d = arrayList2;
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
        return alVar;
    }
}