package defpackage;

import android.util.Log;
import android.widget.ListAdapter;
import com.android.volley.Response;
import de.greenrobot.event.EventBus;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class el implements Response.Listener {
    private /* synthetic */ ej a;

    el(ej ejVar) {
        this.a = ejVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        Log.d(this.a.h, jSONObject.toString());
        this.a.l.setRefreshing(false);
        try {
            if (jSONObject.getInt("Status") > 0) {
                ms.a("GET_CONVERSATION", "SUCCESS", "");
                if (this.a.i != null) {
                    this.a.i.clear();
                }
                this.a.i = my.a(jSONObject);
                if (this.a.i == null || this.a.i.size() <= 0) {
                    return;
                }
                this.a.p.setText(((my) this.a.i.get(0)).b);
                this.a.q.setText("Tài khoản cần hỗ trợ: " + this.a.c.e());
                this.a.j.setVisibility(0);
                this.a.m.setVisibility(8);
                if (this.a.C != null) {
                    this.a.C.clear();
                }
                for (my myVar : this.a.i) {
                    if (myVar.e == 1) {
                        this.a.C.add(new qj(myVar, this.a.c.d()));
                    } else if (myVar.e == 0) {
                        this.a.C.add(new qh(myVar));
                    }
                }
                EventBus.getDefault().post(new na(""));
                this.a.k = new g(this.a.b, this.a.C);
                this.a.j.setAdapter((ListAdapter) this.a.k);
                this.a.k.notifyDataSetChanged();
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}