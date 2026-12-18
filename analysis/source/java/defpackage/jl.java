package defpackage;

import android.app.Activity;
import android.text.TextUtils;
import com.android.volley.Response;
import com.android.volley.VolleyError;
import com.facebook.login.LoginManager;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
final class jl implements Response.ErrorListener {
    private /* synthetic */ je a;

    jl(je jeVar) {
        this.a = jeVar;
    }

    @Override // com.android.volley.Response.ErrorListener
    public final void onErrorResponse(VolleyError volleyError) {
        LoginManager.getInstance().logOut();
        if (this.a.f != null && !((Activity) this.a.b).isFinishing() && this.a.f.isShowing()) {
            this.a.f.dismiss();
        }
        if (volleyError != null && !TextUtils.isEmpty(volleyError.getMessage())) {
            ms.a("CONNECT_FB", "CONNECTION_ERROR", volleyError.getMessage());
        } else {
            ms.a("CONNECT_FB", "CONNECTION_ERROR", "");
        }
        d.a(this.a.b, this.a.b.getString(R.string.maintain_error_message));
    }
}