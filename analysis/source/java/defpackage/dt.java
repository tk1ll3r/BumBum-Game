package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.widgets.TExpandableTextView;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class dt implements Response.Listener {
    private /* synthetic */ dr a;

    dt(dr drVar) {
        this.a = drVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (!((Activity) this.a.b).isFinishing() && this.a.f != null && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (!z || i != 0) {
                if (i != -2) {
                    String string = jSONObject.getString("message");
                    ms.a("TOPUP_POLICY", "ERROR", string);
                    d.a(this.a.b, string);
                    return;
                }
                try {
                    al alVarA = al.a(new JSONObject(pp.a(this.a.b.getPackageName(), "config.sdk")));
                    Intent intent = new Intent(this.a.b, (Class<?>) AuthenActivity.class);
                    Bundle bundle = new Bundle();
                    bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) alVarA.b);
                    intent.putExtras(bundle);
                    this.a.b.startActivity(intent);
                    return;
                } catch (Exception e) {
                    e.printStackTrace();
                    return;
                }
            }
            ms.a("TOPUP_POLICY", "SUCCESS", "");
            this.a.A = oo.a(jSONObject);
            if (this.a.A == null || this.a.A.size() <= 0) {
                return;
            }
            for (oo ooVar : this.a.A) {
                TExpandableTextView tExpandableTextView = new TExpandableTextView(this.a.b);
                if (!TextUtils.isEmpty(ooVar.a) && !TextUtils.isEmpty(ooVar.b)) {
                    tExpandableTextView.setContentText(ooVar.a, ooVar.b);
                    this.a.t.addView(tExpandableTextView);
                }
            }
            this.a.t.setVisibility(0);
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}