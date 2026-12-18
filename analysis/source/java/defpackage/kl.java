package defpackage;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.widget.ListAdapter;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.AuthenActivity;
import java.util.ArrayList;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class kl implements Response.Listener {
    private /* synthetic */ kk a;

    kl(kk kkVar) {
        this.a = kkVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.b(this.a.h, jSONObject.toString());
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        try {
            boolean z = jSONObject.getBoolean("status");
            int i = jSONObject.getInt("error_code");
            if (z && i == 0) {
                ms.a("GET_TRANS_HISTORY", "SUCCESS", "");
                this.a.i.setVisibility(8);
                this.a.k = og.a(jSONObject);
                if (this.a.k == null || this.a.k.size() <= 0) {
                    return;
                }
                this.a.l = new z(this.a.b, this.a.k);
                this.a.j.setAdapter((ListAdapter) this.a.l);
                this.a.l.notifyDataSetChanged();
                return;
            }
            if (i != -2) {
                if (z || i != 1) {
                    return;
                }
                this.a.i.setVisibility(0);
                ms.a("GET_TRANS_HISTORY", "ERROR", String.valueOf(i));
                return;
            }
            try {
                al alVarA = al.a(new JSONObject(pp.a(this.a.b.getPackageName(), "config.sdk")));
                Intent intent = new Intent(this.a.b, (Class<?>) AuthenActivity.class);
                Bundle bundle = new Bundle();
                bundle.putStringArrayList("com.vtcmobile.gamesdk.login.methods", (ArrayList) alVarA.b);
                intent.putExtras(bundle);
                this.a.b.startActivity(intent);
            } catch (Exception e) {
                e.printStackTrace();
            }
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
    }
}