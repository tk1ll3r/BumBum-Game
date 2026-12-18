package defpackage;

import android.R;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.text.TextUtils;
import android.util.Log;
import android.view.ContextThemeWrapper;
import android.view.View;
import android.view.animation.Animation;
import android.widget.Toast;
import com.android.volley.toolbox.NetworkImageView;
import com.vtcmobile.gamesdk.widgets.ScoinTextView;
import java.security.InvalidKeyException;
import java.security.KeyFactory;
import java.security.NoSuchAlgorithmException;
import java.security.PublicKey;
import java.security.Signature;
import java.security.SignatureException;
import java.security.spec.InvalidKeySpecException;
import java.security.spec.X509EncodedKeySpec;

/* JADX INFO: loaded from: classes.dex */
public class d {
    public static Animation e;
    public static Animation f;
    public static int g;
    public static int h;
    ScoinTextView a;
    ScoinTextView b;
    NetworkImageView c;
    ScoinTextView d;

    private d() {
    }

    /* synthetic */ d(byte b) {
        this();
    }

    public static void a(Context context, String str) {
        Toast.makeText(context, str, 0).show();
    }

    public static boolean a(String str, String str2, String str3) {
        if (TextUtils.isEmpty(str2) || TextUtils.isEmpty(str) || TextUtils.isEmpty(str3)) {
            Log.e("IABUtil/Security", "Purchase verification failed: missing data.");
            return false;
        }
        return a(a(str), str2, str3);
    }

    private static PublicKey a(String str) {
        try {
            return KeyFactory.getInstance("RSA").generatePublic(new X509EncodedKeySpec(ot.a(str)));
        } catch (NoSuchAlgorithmException e2) {
            throw new RuntimeException(e2);
        } catch (InvalidKeySpecException e3) {
            Log.e("IABUtil/Security", "Invalid key specification.");
            throw new IllegalArgumentException(e3);
        } catch (ou e4) {
            Log.e("IABUtil/Security", "Base64 decoding failed.");
            throw new IllegalArgumentException(e4);
        }
    }

    private static boolean a(PublicKey publicKey, String str, String str2) {
        try {
            Signature signature = Signature.getInstance("SHA1withRSA");
            signature.initVerify(publicKey);
            signature.update(str.getBytes());
            if (!signature.verify(ot.a(str2))) {
                Log.e("IABUtil/Security", "Signature verification failed.");
                return false;
            }
            return true;
        } catch (InvalidKeyException e2) {
            Log.e("IABUtil/Security", "Invalid key specification.");
            return false;
        } catch (NoSuchAlgorithmException e3) {
            Log.e("IABUtil/Security", "NoSuchAlgorithmException.");
            return false;
        } catch (SignatureException e4) {
            Log.e("IABUtil/Security", "Signature exception.");
            return false;
        } catch (ou e5) {
            Log.e("IABUtil/Security", "Base64 decoding failed.");
            return false;
        }
    }

    public static boolean a(int i, View view) {
        return i == view.getMeasuredHeight();
    }

    public static void a(Context context, int i, DialogInterface.OnClickListener onClickListener) {
        String string = context.getResources().getString(i);
        AlertDialog.Builder builder = new AlertDialog.Builder(new ContextThemeWrapper(context, R.style.Theme.Holo.Light));
        builder.setMessage(string);
        builder.setPositiveButton(com.vtcmobile.gamesdk.R.string.ok, onClickListener);
        builder.setNegativeButton(com.vtcmobile.gamesdk.R.string.cancel, onClickListener);
        builder.setCancelable(false);
        try {
            if (!((Activity) context).isFinishing()) {
                builder.show();
            }
        } catch (Exception e2) {
        }
    }

    public static void a(Context context, String str, CharSequence charSequence, DialogInterface.OnClickListener onClickListener) {
        AlertDialog.Builder builder = new AlertDialog.Builder(new ContextThemeWrapper(context, R.style.Theme.Holo.Light));
        builder.setMessage(charSequence);
        builder.setTitle(str);
        builder.setPositiveButton(com.vtcmobile.gamesdk.R.string.ok, onClickListener);
        builder.setNegativeButton(com.vtcmobile.gamesdk.R.string.cancel, onClickListener);
        builder.setCancelable(false);
        try {
            if (!((Activity) context).isFinishing()) {
                builder.show();
            }
        } catch (Exception e2) {
        }
    }

    public static void b(Context context, String str, CharSequence charSequence, DialogInterface.OnClickListener onClickListener) {
        AlertDialog.Builder builder = new AlertDialog.Builder(new ContextThemeWrapper(context, R.style.Theme.Holo.Light));
        builder.setTitle(str);
        builder.setMessage(charSequence);
        builder.setPositiveButton(com.vtcmobile.gamesdk.R.string.ok, onClickListener);
        builder.setCancelable(false);
        try {
            if (!((Activity) context).isFinishing()) {
                builder.show();
            }
        } catch (Exception e2) {
        }
    }
}