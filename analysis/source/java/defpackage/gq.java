package defpackage;

import android.widget.ListAdapter;
import com.android.volley.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class gq implements Response.Listener {
    private /* synthetic */ gl a;

    gq(gl glVar) {
        this.a = glVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.a(this.a.h, jSONObject.toString());
        this.a.l.setRefreshing(false);
        try {
            if (jSONObject.getInt("Status") > 0) {
                ms.a("GET_LIST_ISSUE", "SUCCESS", "");
                this.a.i.clear();
                this.a.i.addAll(om.a(jSONObject));
                if (this.a.i == null || this.a.i.size() <= 0) {
                    this.a.m.setVisibility(8);
                    this.a.n.setVisibility(0);
                    this.a.o.setVisibility(8);
                } else {
                    this.a.j.setVisibility(0);
                    this.a.m.setVisibility(8);
                    this.a.o.setVisibility(8);
                    this.a.k = new t(this.a.b, this.a.i, this.a.e, this.a.c.d());
                    this.a.j.setAdapter((ListAdapter) this.a.k);
                    this.a.k.notifyDataSetChanged();
                }
            } else {
                this.a.o.setVisibility(0);
                this.a.m.setVisibility(8);
                this.a.n.setVisibility(8);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}