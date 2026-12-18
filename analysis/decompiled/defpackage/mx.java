package defpackage;

import android.content.Context;
import android.graphics.Bitmap;
import com.android.volley.RequestQueue;
import com.android.volley.toolbox.ImageLoader;
import com.android.volley.toolbox.Volley;

/* JADX INFO: loaded from: classes.dex */
public class mx {
    private static mx a;
    private static RequestQueue b;
    private static ImageLoader c;
    private static int d = 10485760;
    private static Bitmap.CompressFormat e = Bitmap.CompressFormat.PNG;

    public static mx a(Context context) {
        if (a == null) {
            synchronized (mx.class) {
                if (a == null) {
                    a = new mx(context);
                }
            }
        }
        return a;
    }

    private mx(Context context) {
        b = Volley.newRequestQueue(context);
        c = new ImageLoader(b, new aj(context, "photos", d, e, 100));
    }

    public static RequestQueue a() {
        if (b != null) {
            return b;
        }
        throw new IllegalStateException("RequestQueue not initialized");
    }

    public static ImageLoader b() {
        if (c != null) {
            return c;
        }
        throw new IllegalStateException("ImageLoader not initialized");
    }
}