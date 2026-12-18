package defpackage;

import android.content.Context;
import android.util.Log;

/* JADX INFO: loaded from: classes.dex */
public final class mt {
    private boolean a;

    public mt(Context context) {
        this.a = false;
        this.a = mw.a().a(context).f();
    }

    public final void a(String str, String str2) {
        if (this.a) {
            Log.d(str, str2);
        }
    }

    public final void b(String str, String str2) {
        if (this.a) {
            Log.i(str, str2);
        }
    }

    public final void c(String str, String str2) {
        if (this.a) {
            Log.e(str, str2);
        }
    }
}