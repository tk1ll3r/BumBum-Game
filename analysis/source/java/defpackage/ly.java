package defpackage;

import android.graphics.Bitmap;
import com.android.volley.Response;

/* JADX INFO: loaded from: classes.dex */
final class ly implements Response.Listener {
    private /* synthetic */ ll a;

    ly(ll llVar) {
        this.a = llVar;
    }

    @Override // com.android.volley.Response.Listener
    public final /* synthetic */ void onResponse(Object obj) {
        Bitmap bitmap = (Bitmap) obj;
        if (bitmap == null || this.a.r == null) {
            return;
        }
        this.a.r.setImageBitmap(bitmap);
    }
}