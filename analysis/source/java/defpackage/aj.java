package defpackage;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import com.android.volley.toolbox.ImageLoader;
import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;

/* JADX INFO: loaded from: classes.dex */
public final class aj implements ImageLoader.ImageCache {
    private static int c = 8192;
    private ac a;
    private Bitmap.CompressFormat b;
    private int d;

    public aj(Context context, String str, int i, Bitmap.CompressFormat compressFormat, int i2) {
        this.b = Bitmap.CompressFormat.JPEG;
        this.d = 70;
        try {
            this.a = ac.a(new File(String.valueOf(context.getCacheDir().getPath()) + File.separator + str), 1, 1, i);
            this.b = compressFormat;
            this.d = 100;
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    private boolean a(Bitmap bitmap, af afVar) throws Throwable {
        BufferedOutputStream bufferedOutputStream;
        try {
            bufferedOutputStream = new BufferedOutputStream(afVar.a(0), c);
            try {
                boolean zCompress = bitmap.compress(this.b, this.d, bufferedOutputStream);
                bufferedOutputStream.close();
                return zCompress;
            } catch (Throwable th) {
                th = th;
                if (bufferedOutputStream != null) {
                    bufferedOutputStream.close();
                }
                throw th;
            }
        } catch (Throwable th2) {
            th = th2;
            bufferedOutputStream = null;
        }
    }

    @Override // com.android.volley.toolbox.ImageLoader.ImageCache
    public final void putBitmap(String str, Bitmap bitmap) {
        af afVarA = null;
        try {
            afVarA = this.a.a(str.toLowerCase().replaceAll("[^a-z0-9_-]{1,120}", ""), -1L);
            if (afVarA != null) {
                if (a(bitmap, afVarA)) {
                    this.a.a();
                    if (afVarA.c) {
                        afVarA.d.a(afVarA, false);
                        afVarA.d.b(afVarA.a.a);
                    } else {
                        afVarA.d.a(afVarA, true);
                    }
                } else {
                    afVarA.a();
                }
            }
        } catch (IOException e) {
            if (afVarA != null) {
                try {
                    afVarA.a();
                } catch (IOException e2) {
                }
            }
        }
    }

    /* JADX WARN: Code duplicated, block: B:25:0x004b  */
    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r0v0, types: [ai] */
    /* JADX WARN: Type inference failed for: r0v11 */
    /* JADX WARN: Type inference failed for: r0v12 */
    /* JADX WARN: Type inference failed for: r0v13 */
    /* JADX WARN: Type inference failed for: r0v14 */
    /* JADX WARN: Type inference failed for: r0v15 */
    /* JADX WARN: Type inference failed for: r0v16 */
    /* JADX WARN: Type inference failed for: r0v17 */
    /* JADX WARN: Type inference failed for: r0v6, types: [android.graphics.Bitmap] */
    /* JADX WARN: Type inference failed for: r0v9 */
    @Override // com.android.volley.toolbox.ImageLoader.ImageCache
    public final Bitmap getBitmap(String str) throws Throwable {
        Throwable th;
        ai aiVarA;
        Bitmap bitmapDecodeStream;
        ?? r0 = 0;
        r0 = 0;
        r0 = 0;
        r0 = 0;
        r0 = 0;
        r0 = 0;
        r0 = 0;
        try {
            try {
                aiVarA = this.a.a(str.toLowerCase().replaceAll("[^a-z0-9_-]{1,120}", ""));
                if (aiVarA != null) {
                    try {
                        InputStream inputStream = aiVarA.a[0];
                        if (inputStream != null) {
                            bitmapDecodeStream = BitmapFactory.decodeStream(new BufferedInputStream(inputStream, c));
                        }
                        if (aiVarA != null) {
                            r0 = bitmapDecodeStream;
                            aiVarA.close();
                        }
                    } catch (IOException e) {
                        e = e;
                        e.printStackTrace();
                        if (aiVarA != null) {
                            aiVarA.close();
                        }
                    } catch (OutOfMemoryError e2) {
                        if (aiVarA != null) {
                            aiVarA.close();
                        }
                    }
                } else if (aiVarA != null) {
                    aiVarA.close();
                }
            } catch (Throwable th2) {
                th = th2;
                if (0 != 0) {
                    r0.close();
                }
                throw th;
            }
        } catch (IOException e3) {
            e = e3;
            aiVarA = null;
        } catch (OutOfMemoryError e4) {
            aiVarA = null;
        } catch (Throwable th3) {
            th = th3;
            if (0 != 0) {
                r0.close();
            }
            throw th;
        }
        r0 = bitmapDecodeStream;
        return r0;
    }
}