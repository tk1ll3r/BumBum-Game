package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.widget.SpinnerAdapter;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import com.vtcmobile.gamesdk.R;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class dx implements Response.Listener {
    private /* synthetic */ dr a;

    dx(dr drVar) {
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
                    ms.a("GET_CARD_LIST", "ERROR", string);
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
            ms.a("GET_CARD_LIST", "SUCCESS", "");
            this.a.q = ns.a(jSONObject);
            if (this.a.q == null || this.a.q.size() <= 0) {
                return;
            }
            this.a.q.add(new ns(-1, "Chọn loại thẻ"));
            this.a.r = new e(this.a.b, R.layout.card_item, this.a.q);
            this.a.r.setDropDownViewResource(R.layout.simple_spinner_dropdown_item);
            this.a.p.setAdapter((SpinnerAdapter) this.a.r);
            this.a.p.setSelection(this.a.q.size());
            this.a.j.setFocusableInTouchMode(true);
            this.a.j.setFocusable(true);
            this.a.i.setFocusableInTouchMode(true);
            this.a.i.setFocusable(true);
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}