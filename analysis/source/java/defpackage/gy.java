package defpackage;

import android.text.TextUtils;
import com.android.volley.Response;
import com.vtcmobile.gamesdk.models.NotificationModel;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
final class gy implements Response.Listener {
    private /* synthetic */ gs a;

    gy(gs gsVar) {
        this.a = gsVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        JSONObject jSONObject = (JSONObject) obj;
        this.a.d.a(this.a.h, jSONObject.toString());
        this.a.l.setRefreshing(false);
        try {
            if (jSONObject.getInt("Status") > 0) {
                ms.a("GET_NOTIFICATION", "SUCCESS", "");
                this.a.i.clear();
                if (NotificationModel.getList(jSONObject) != null) {
                    this.a.i.addAll(NotificationModel.getList(jSONObject));
                }
                if (this.a.i != null && this.a.i.size() > 0) {
                    this.a.u.clear();
                    for (NotificationModel notificationModel : this.a.i) {
                        if (TextUtils.equals("NEWS", notificationModel.g)) {
                            this.a.u.add(new qd(notificationModel));
                        } else {
                            this.a.u.add(new qf(notificationModel));
                        }
                    }
                    this.a.k.notifyDataSetChanged();
                }
            } else {
                this.a.o.setVisibility(0);
                this.a.m.setVisibility(8);
                this.a.n.setVisibility(8);
            }
            if (this.a.k.getCount() == 0) {
                gs.o(this.a);
            } else {
                gs.p(this.a);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}