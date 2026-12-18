package defpackage;

import android.graphics.Bitmap;
import com.android.volley.Response;

/* JADX INFO: loaded from: classes.dex */
final class mj implements Response.Listener {
    private /* synthetic */ mi a;

    mj(mi miVar) {
        this.a = miVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        Bitmap bitmap = (Bitmap) obj;
        if (bitmap == null || this.a.a.r == null) {
            return;
        }
        this.a.a.r.setImageBitmap(bitmap);
    }
}