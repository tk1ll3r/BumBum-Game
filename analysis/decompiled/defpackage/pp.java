package defpackage;

import android.accounts.Account;
import android.accounts.AccountManager;
import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Matrix;
import android.media.ExifInterface;
import android.net.Uri;
import android.os.Bundle;
import android.os.Environment;
import android.support.v4.app.ActivityCompat;
import android.telephony.TelephonyManager;
import android.text.TextUtils;
import android.util.DisplayMetrics;
import com.facebook.AccessToken;
import com.facebook.FacebookSdk;
import com.facebook.appevents.AppEventsConstants;
import com.google.android.gms.common.GooglePlayServicesUtil;
import com.vtcmobile.gamesdk.R;
import java.io.BufferedOutputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.UnsupportedEncodingException;
import java.math.BigInteger;
import java.security.InvalidKeyException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.text.DecimalFormat;
import java.text.NumberFormat;
import java.text.SimpleDateFormat;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.UUID;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.NoSuchPaddingException;
import javax.crypto.spec.SecretKeySpec;
import khandroid.ext.apache.http.impl.client.cache.CacheConfig;

/* JADX INFO: loaded from: classes.dex */
public final class pp {
    private static String b = String.valueOf(Environment.getExternalStorageDirectory().getAbsolutePath()) + "/";
    public static final String a = String.valueOf(b) + ".scoin/data/";
    private static String[] c = {"android.permission.GET_ACCOUNTS"};

    public static String a(Context context) throws Throwable {
        try {
            String strG = g("sid.sdk");
            if (!TextUtils.isEmpty(strG)) {
                return strG;
            }
            String strA = a(String.valueOf(UUID.randomUUID().toString()) + context.getPackageName());
            File file = new File(String.valueOf(a) + ".data/");
            if (!file.exists()) {
                file.mkdirs();
            }
            try {
                BufferedOutputStream bufferedOutputStream = new BufferedOutputStream(new FileOutputStream(new File(String.valueOf(a) + ".data/", "sid.sdk")));
                bufferedOutputStream.write(a(h("trungnn@scoin"), strA.getBytes()));
                bufferedOutputStream.flush();
                bufferedOutputStream.close();
                return strA;
            } catch (FileNotFoundException e) {
                e.printStackTrace();
                return strA;
            } catch (IOException e2) {
                e2.printStackTrace();
                return strA;
            } catch (Exception e3) {
                e3.printStackTrace();
                return strA;
            }
        } catch (Exception e4) {
            e4.printStackTrace();
            return "";
        }
    }

    public static String a(String str) {
        if (str != null) {
            try {
                MessageDigest messageDigest = MessageDigest.getInstance("MD5");
                messageDigest.update(str.getBytes());
                str = new BigInteger(1, messageDigest.digest()).toString(16);
                while (str.length() < 32) {
                    str = AppEventsConstants.EVENT_PARAM_VALUE_NO + str;
                }
            } catch (NoSuchAlgorithmException e) {
                e.printStackTrace();
            }
        }
        return str;
    }

    public static void a(String str, String str2, String str3) {
        File file = new File(String.valueOf(a) + str2 + ".data/");
        if (!file.exists()) {
            file.mkdirs();
        }
        try {
            BufferedOutputStream bufferedOutputStream = new BufferedOutputStream(new FileOutputStream(new File(String.valueOf(a) + str2 + ".data/", str3)));
            bufferedOutputStream.write(a(h("trungnn@scoin"), str.getBytes()));
            bufferedOutputStream.flush();
            bufferedOutputStream.close();
        } catch (FileNotFoundException e) {
            e.printStackTrace();
        } catch (IOException e2) {
            e2.printStackTrace();
        } catch (Exception e3) {
            e3.printStackTrace();
        }
    }

    /* JADX WARN: Code duplicated, block: B:62:0x00a1 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    public static String a(String str, String str2) throws Throwable {
        FileInputStream fileInputStream;
        File file = new File(String.valueOf(a) + str + ".data/" + str2);
        if (!file.exists()) {
            return "";
        }
        try {
            try {
                fileInputStream = new FileInputStream(file);
                try {
                    byte[] bArr = new byte[(int) file.length()];
                    fileInputStream.read(bArr);
                    String str3 = new String(b(h("trungnn@scoin"), bArr));
                    try {
                        fileInputStream.close();
                        return str3;
                    } catch (IOException e) {
                        System.out.println("Error while closing stream: " + e);
                        return str3;
                    }
                } catch (FileNotFoundException e2) {
                    e = e2;
                    System.out.println("File not found" + e);
                    if (fileInputStream != null) {
                        try {
                            fileInputStream.close();
                        } catch (IOException e3) {
                            System.out.println("Error while closing stream: " + e3);
                        }
                    }
                    if (fileInputStream != null) {
                        try {
                            fileInputStream.close();
                            return "";
                        } catch (IOException e4) {
                            System.out.println("Error while closing stream: " + e4);
                            return "";
                        }
                    }
                    return "";
                } catch (IOException e5) {
                    e = e5;
                    System.out.println("Exception while reading file " + e);
                    if (fileInputStream != null) {
                        try {
                            fileInputStream.close();
                        } catch (IOException e6) {
                            System.out.println("Error while closing stream: " + e6);
                        }
                    }
                    if (fileInputStream != null) {
                        try {
                            fileInputStream.close();
                            return "";
                        } catch (IOException e7) {
                            System.out.println("Error while closing stream: " + e7);
                            return "";
                        }
                    }
                    return "";
                }
            } catch (Throwable th) {
                th = th;
                if (fileInputStream != null) {
                    try {
                        fileInputStream.close();
                    } catch (IOException e8) {
                        System.out.println("Error while closing stream: " + e8);
                    }
                }
                throw th;
            }
        } catch (FileNotFoundException e9) {
            e = e9;
            fileInputStream = null;
        } catch (IOException e10) {
            e = e10;
            fileInputStream = null;
        } catch (Throwable th2) {
            th = th2;
            fileInputStream = null;
            if (fileInputStream != null) {
                fileInputStream.close();
            }
            throw th;
        }
    }

    /* JADX WARN: Code duplicated, block: B:52:0x009d A[EXC_TOP_SPLITTER, SYNTHETIC] */
    private static String g(String str) throws Throwable {
        FileInputStream fileInputStream;
        File file = new File(String.valueOf(a) + ".data/" + str);
        if (!file.exists()) {
            return "";
        }
        try {
            try {
                fileInputStream = new FileInputStream(file);
                try {
                    byte[] bArr = new byte[(int) file.length()];
                    fileInputStream.read(bArr);
                    String str2 = new String(b(h("trungnn@scoin"), bArr));
                    try {
                        fileInputStream.close();
                        return str2;
                    } catch (IOException e) {
                        System.out.println("Error while closing stream: " + e);
                        return str2;
                    }
                } catch (FileNotFoundException e2) {
                    e = e2;
                    System.out.println("File not found" + e);
                    if (fileInputStream != null) {
                        try {
                            fileInputStream.close();
                        } catch (IOException e3) {
                            System.out.println("Error while closing stream: " + e3);
                        }
                    }
                    if (fileInputStream != null) {
                        try {
                            fileInputStream.close();
                            return "";
                        } catch (IOException e4) {
                            System.out.println("Error while closing stream: " + e4);
                            return "";
                        }
                    }
                    return "";
                } catch (IOException e5) {
                    e = e5;
                    System.out.println("Exception while reading file " + e);
                    if (fileInputStream != null) {
                        try {
                            fileInputStream.close();
                        } catch (IOException e6) {
                            System.out.println("Error while closing stream: " + e6);
                        }
                    }
                    if (fileInputStream != null) {
                        try {
                            fileInputStream.close();
                            return "";
                        } catch (IOException e7) {
                            System.out.println("Error while closing stream: " + e7);
                            return "";
                        }
                    }
                    return "";
                }
            } catch (Throwable th) {
                th = th;
                if (fileInputStream != null) {
                    try {
                        fileInputStream.close();
                    } catch (IOException e8) {
                        System.out.println("Error while closing stream: " + e8);
                    }
                }
                throw th;
            }
        } catch (FileNotFoundException e9) {
            e = e9;
            fileInputStream = null;
        } catch (IOException e10) {
            e = e10;
            fileInputStream = null;
        } catch (Throwable th2) {
            th = th2;
            fileInputStream = null;
            if (fileInputStream != null) {
                fileInputStream.close();
            }
            throw th;
        }
    }

    private static byte[] h(String str) throws NoSuchAlgorithmException, UnsupportedEncodingException {
        byte[] bytes = str.getBytes("UTF-8");
        KeyGenerator keyGenerator = KeyGenerator.getInstance("AES");
        SecureRandom secureRandom = SecureRandom.getInstance("SHA1PRNG", new ow());
        secureRandom.setSeed(bytes);
        keyGenerator.init(128, secureRandom);
        return keyGenerator.generateKey().getEncoded();
    }

    private static byte[] a(byte[] bArr, byte[] bArr2) throws NoSuchPaddingException, NoSuchAlgorithmException, InvalidKeyException {
        SecretKeySpec secretKeySpec = new SecretKeySpec(bArr, "AES");
        Cipher cipher = Cipher.getInstance("AES");
        cipher.init(1, secretKeySpec);
        return cipher.doFinal(bArr2);
    }

    private static byte[] b(byte[] bArr, byte[] bArr2) throws NoSuchPaddingException, NoSuchAlgorithmException, InvalidKeyException {
        SecretKeySpec secretKeySpec = new SecretKeySpec(bArr, "AES");
        Cipher cipher = Cipher.getInstance("AES");
        cipher.init(2, secretKeySpec);
        return cipher.doFinal(bArr2);
    }

    /* JADX WARN: Unreachable blocks removed: 1, instructions: 1 */
    public static String b(Context context) {
        String string;
        try {
            Bundle bundle = context.getPackageManager().getApplicationInfo(context.getPackageName(), 128).metaData;
            if (bundle == null || (string = bundle.getString(FacebookSdk.APPLICATION_ID_PROPERTY)) == null) {
                return "";
            }
            return string;
        } catch (PackageManager.NameNotFoundException e) {
            e.printStackTrace();
            return "";
        }
    }

    public static int a(Context context, int i) {
        return (int) ((context.getResources().getDisplayMetrics().density * i) + 0.5f);
    }

    public static int c(Context context) {
        try {
            return context.getPackageManager().getPackageInfo(context.getPackageName(), 128).versionCode;
        } catch (PackageManager.NameNotFoundException e) {
            throw new RuntimeException("Could not get package name: " + e);
        }
    }

    public static String d(Context context) {
        try {
            return context.getPackageManager().getPackageInfo(context.getPackageName(), 128).versionName;
        } catch (PackageManager.NameNotFoundException e) {
            throw new RuntimeException("Could not get package name: " + e);
        }
    }

    public static String e(Context context) {
        return ((TelephonyManager) context.getSystemService("phone")).getNetworkOperatorName();
    }

    public static Account[] a(AccountManager accountManager) {
        return accountManager.getAccountsByType("com.google");
    }

    public static String[] a(Account[] accountArr) {
        String[] strArr = new String[accountArr.length];
        for (int i = 0; i < strArr.length; i++) {
            strArr[i] = accountArr[i].name;
        }
        return strArr;
    }

    public static String a(Activity activity) {
        DisplayMetrics displayMetrics = new DisplayMetrics();
        activity.getWindowManager().getDefaultDisplay().getMetrics(displayMetrics);
        int i = displayMetrics.widthPixels;
        int i2 = displayMetrics.heightPixels;
        int i3 = displayMetrics.densityDpi;
        double d = ((double) i) / ((double) i3);
        double dRound = Math.round(Math.sqrt(Math.pow(((double) i2) / ((double) i3), 2.0d) + Math.pow(d, 2.0d)));
        if (dRound < 7.0d) {
            return "phone";
        }
        if (dRound >= 7.0d && dRound < 10.0d) {
            return "tablet7";
        }
        if (dRound >= 10.0d) {
            return "tablet10";
        }
        return "phone";
    }

    public static boolean f(Context context) {
        Intent intent = new Intent("android.intent.action.VIEW");
        intent.setType("vnd.android-dir/mms-sms");
        return context.getPackageManager().queryIntentActivities(intent, 32).size() > 0;
    }

    public static String g(Context context) {
        try {
            InputStream inputStreamOpenRawResource = context.getResources().openRawResource(R.raw.agency);
            byte[] bArr = new byte[inputStreamOpenRawResource.available()];
            inputStreamOpenRawResource.read(bArr);
            return new String(bArr);
        } catch (Exception e) {
            try {
                e.printStackTrace();
                return "";
            } catch (Exception e2) {
                e2.printStackTrace();
                return "";
            }
        }
    }

    public static String a() {
        return "img_" + System.currentTimeMillis() + ".jpg";
    }

    public static String b(String str) {
        return str.substring(str.lastIndexOf("/") + 1, str.length());
    }

    public static void a(Context context, String str) {
        Intent intent = new Intent("android.intent.action.VIEW");
        intent.setDataAndType(Uri.fromFile(new File(str)), "application/vnd.android.package-archive");
        intent.setFlags(268435456);
        context.startActivity(intent);
    }

    public static String a(double d) {
        DecimalFormat decimalFormat = (DecimalFormat) NumberFormat.getInstance(Locale.GERMAN);
        decimalFormat.getDecimalFormatSymbols().setGroupingSeparator('.');
        return decimalFormat.format(d);
    }

    public static String b(double d) {
        DecimalFormat decimalFormat = (DecimalFormat) NumberFormat.getInstance(Locale.GERMAN);
        decimalFormat.getDecimalFormatSymbols().setGroupingSeparator('.');
        String str = decimalFormat.format(d);
        return str.startsWith("-") ? String.valueOf(str) + " vnđ" : "+" + str + " vnđ";
    }

    public static String c(String str) {
        return str.substring(0, 5);
    }

    private static Bitmap a(Bitmap bitmap, int i) {
        Matrix matrix = new Matrix();
        switch (i) {
            case 1:
            default:
                return bitmap;
            case 2:
                matrix.setScale(-1.0f, 1.0f);
                break;
            case 3:
                matrix.setRotate(180.0f);
                break;
            case 4:
                matrix.setRotate(180.0f);
                matrix.postScale(-1.0f, 1.0f);
                break;
            case 5:
                matrix.setRotate(90.0f);
                matrix.postScale(-1.0f, 1.0f);
                break;
            case 6:
                matrix.setRotate(90.0f);
                break;
            case 7:
                matrix.setRotate(-90.0f);
                matrix.postScale(-1.0f, 1.0f);
                break;
            case 8:
                matrix.setRotate(-90.0f);
                break;
        }
        try {
            Bitmap bitmapCreateBitmap = Bitmap.createBitmap(bitmap, 0, 0, bitmap.getWidth(), bitmap.getHeight(), matrix, true);
            if (bitmap != bitmapCreateBitmap) {
                bitmap.recycle();
            }
            return bitmapCreateBitmap;
        } catch (OutOfMemoryError e) {
            e.printStackTrace();
            return null;
        }
    }

    public static byte[] a(Context context, Uri uri, int i, int i2) {
        if (!"mounted".equals(Environment.getExternalStorageState())) {
            return null;
        }
        try {
            int attributeInt = new ExifInterface(uri.getPath()).getAttributeInt("Orientation", 1);
            InputStream inputStreamOpenInputStream = context.getContentResolver().openInputStream(uri);
            BitmapFactory.Options options = new BitmapFactory.Options();
            options.inJustDecodeBounds = true;
            BitmapFactory.decodeStream(inputStreamOpenInputStream, null, options);
            options.inSampleSize = a(options, i, i2);
            options.inJustDecodeBounds = false;
            InputStream inputStreamOpenInputStream2 = context.getContentResolver().openInputStream(uri);
            Bitmap bitmapDecodeStream = BitmapFactory.decodeStream(inputStreamOpenInputStream2, null, options);
            inputStreamOpenInputStream2.close();
            Bitmap bitmapA = a(bitmapDecodeStream, attributeInt);
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            if (bitmapA == null) {
                return null;
            }
            bitmapA.compress(Bitmap.CompressFormat.JPEG, 80, byteArrayOutputStream);
            return byteArrayOutputStream.toByteArray();
        } catch (Exception e) {
            return null;
        }
    }

    public static Bitmap b(Context context, Uri uri, int i, int i2) {
        if (!"mounted".equals(Environment.getExternalStorageState())) {
            return null;
        }
        try {
            int attributeInt = new ExifInterface(uri.getPath()).getAttributeInt("Orientation", 1);
            InputStream inputStreamOpenInputStream = context.getContentResolver().openInputStream(uri);
            BitmapFactory.Options options = new BitmapFactory.Options();
            options.inJustDecodeBounds = true;
            BitmapFactory.decodeStream(inputStreamOpenInputStream, null, options);
            options.inSampleSize = a(options, 100, 100);
            options.inJustDecodeBounds = false;
            InputStream inputStreamOpenInputStream2 = context.getContentResolver().openInputStream(uri);
            Bitmap bitmapDecodeStream = BitmapFactory.decodeStream(inputStreamOpenInputStream2, null, options);
            inputStreamOpenInputStream2.close();
            Bitmap bitmapA = a(bitmapDecodeStream, attributeInt);
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            if (bitmapA == null) {
                return null;
            }
            bitmapA.compress(Bitmap.CompressFormat.JPEG, 80, byteArrayOutputStream);
            return bitmapA;
        } catch (Exception e) {
            return null;
        }
    }

    public static boolean h(Context context) {
        return GooglePlayServicesUtil.isGooglePlayServicesAvailable(context) == 0;
    }

    public static boolean a(String str, Context context) {
        Iterator<ApplicationInfo> it = context.getPackageManager().getInstalledApplications(128).iterator();
        while (it.hasNext()) {
            if (TextUtils.equals(str, it.next().packageName)) {
                return true;
            }
        }
        return false;
    }

    public static String d(String str) {
        try {
            return new SimpleDateFormat("dd/MM/yyyy hh:mm:ss").format(new SimpleDateFormat("yyyyMMddhhmmss").parse(str));
        } catch (Exception e) {
            e.printStackTrace();
            return "";
        }
    }

    public static String e(String str) {
        int i = Integer.parseInt(str);
        return String.valueOf(String.valueOf("http://mobile.vtc.vn/avatar/account/") + (i / 1000000) + "/" + (i / CacheConfig.DEFAULT_MAX_CACHE_ENTRIES) + "/" + i + "/") + i + ".png.200.200.cache";
    }

    private static int a(BitmapFactory.Options options, int i, int i2) {
        int i3 = options.outHeight;
        int i4 = options.outWidth;
        int i5 = 1;
        if (i3 > i2 || i4 > i) {
            int i6 = i3 / 2;
            int i7 = i4 / 2;
            while (i6 / i5 > i2 && i7 / i5 > i) {
                i5 *= 2;
            }
        }
        return i5;
    }

    public static String f(String str) {
        int length = str.length() - 3;
        return String.valueOf(String.format("%" + length + "s", "").replace(' ', '*')) + str.substring(length);
    }

    /* JADX WARN: Code duplicated, block: B:14:0x002b  */
    /* JADX WARN: Code duplicated, block: B:9:0x001b  */
    public static boolean a(AccessToken accessToken, List list) {
        boolean z;
        if (accessToken == null) {
            return false;
        }
        try {
            List list2 = (List) AccessToken.getCurrentAccessToken().getPermissions();
            Iterator it = list.iterator();
            while (it.hasNext()) {
                if (!list2.contains((String) it.next())) {
                    z = false;
                    return z;
                }
            }
            z = true;
            if (z) {
            }
        } catch (Exception e) {
            return false;
        }
    }

    public static boolean b(Activity activity) {
        if (ActivityCompat.checkSelfPermission(activity, "android.permission.GET_ACCOUNTS") == 0) {
            return true;
        }
        ActivityCompat.requestPermissions(activity, c, 108);
        return false;
    }
}