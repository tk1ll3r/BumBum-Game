package defpackage;

import android.content.Context;
import android.content.res.Resources;
import android.content.res.TypedArray;
import android.graphics.Typeface;
import android.util.AttributeSet;
import android.util.Log;
import android.widget.TextView;
import com.vtcmobile.gamesdk.R;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Hashtable;

/* JADX INFO: loaded from: classes.dex */
public class po {
    private static final String a = po.class.getSimpleName();
    private static final Hashtable b = new Hashtable();

    /* JADX WARN: Code duplicated, block: B:22:0x005f A[Catch: Exception -> 0x0068, TRY_ENTER, TRY_LEAVE, TryCatch #1 {Exception -> 0x0068, blocks: (B:16:0x0038, B:18:0x0040, B:22:0x005f), top: B:28:0x0038 }] */
    public static void a(AttributeSet attributeSet, TextView textView) {
        Typeface typefaceA;
        Context context = textView.getContext();
        TypedArray typedArrayObtainStyledAttributes = context.obtainStyledAttributes(attributeSet, R.styleable.ScoinTextView);
        try {
            String string = typedArrayObtainStyledAttributes.getString(R.styleable.ScoinTextView_typeface);
            typedArrayObtainStyledAttributes.recycle();
            if (string != null && !"".equalsIgnoreCase(string) && b.containsKey(string)) {
                textView.setTypeface((Typeface) b.get(string));
                return;
            }
            if (string == null) {
                typefaceA = a(context, R.raw.roboto_light);
                string = "roboto_light";
            } else {
                try {
                    if (!"".equalsIgnoreCase(string)) {
                        typefaceA = a(context, context.getResources().getIdentifier(string, "raw", context.getPackageName()));
                    } else {
                        typefaceA = a(context, R.raw.roboto_light);
                        string = "roboto_light";
                    }
                } catch (Exception e) {
                    return;
                }
            }
            if (string != null && typefaceA != null) {
                b.put(string, typefaceA);
                textView.setTypeface(typefaceA);
            }
        } catch (Throwable th) {
            typedArrayObtainStyledAttributes.recycle();
            throw th;
        }
    }

    public static Typeface a(Context context, int i) {
        InputStream inputStreamOpenRawResource;
        try {
            inputStreamOpenRawResource = context.getResources().openRawResource(i);
        } catch (Resources.NotFoundException e) {
            Log.e(a, "Could not find font in resources!");
            inputStreamOpenRawResource = null;
        }
        String str = context.getCacheDir() + "/tmp" + System.currentTimeMillis() + ".raw";
        try {
            byte[] bArr = new byte[inputStreamOpenRawResource.available()];
            BufferedOutputStream bufferedOutputStream = new BufferedOutputStream(new FileOutputStream(str));
            while (true) {
                int i2 = inputStreamOpenRawResource.read(bArr);
                if (i2 > 0) {
                    bufferedOutputStream.write(bArr, 0, i2);
                } else {
                    bufferedOutputStream.close();
                    Typeface typefaceCreateFromFile = Typeface.createFromFile(str);
                    new File(str).delete();
                    return typefaceCreateFromFile;
                }
            }
        } catch (IOException e2) {
            Log.e(a, "Error reading in font!");
            return null;
        }
    }
}