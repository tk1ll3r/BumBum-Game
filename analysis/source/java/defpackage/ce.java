package defpackage;

import android.annotation.TargetApi;
import android.content.Context;
import android.content.SharedPreferences;
import android.os.Build;
import android.preference.PreferenceManager;
import android.provider.Settings;
import android.text.TextUtils;
import android.util.Base64;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.Map;
import java.util.Set;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import javax.crypto.spec.SecretKeySpec;

/* JADX INFO: loaded from: classes.dex */
public class ce implements SharedPreferences {
    private static SharedPreferences a;
    private static byte[] b;
    private static boolean c = false;
    private static final String d = ce.class.getName();

    public ce(Context context) {
        if (a == null) {
            a = PreferenceManager.getDefaultSharedPreferences(context);
        }
        try {
            String strA = a(context);
            String string = a.getString(strA, null);
            if (string == null) {
                string = b();
                a.edit().putString(strA, string).commit();
            }
            b = Base64.decode(string, 3);
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }

    private static String a(Context context) {
        SecretKey secretKeyA;
        char[] charArray = context.getPackageName().toCharArray();
        byte[] bytes = b(context).getBytes();
        try {
            secretKeyA = a(charArray, bytes, "PBKDF2WithHmacSHA1", 2000, 256);
        } catch (NoSuchAlgorithmException e) {
            secretKeyA = a(charArray, bytes, "PBEWithMD5AndDES", 2000, 256);
        }
        return Base64.encodeToString(secretKeyA.getEncoded(), 3);
    }

    private static SecretKey a(char[] cArr, byte[] bArr, String str, int i, int i2) {
        return SecretKeyFactory.getInstance(str, "BC").generateSecret(new PBEKeySpec(cArr, bArr, 2000, 256));
    }

    private static String b(Context context) {
        try {
            String str = (String) Build.class.getField("SERIAL").get(null);
            if (TextUtils.isEmpty(str)) {
                return Settings.Secure.getString(context.getContentResolver(), "android_id");
            }
            return str;
        } catch (Exception e) {
            return Settings.Secure.getString(context.getContentResolver(), "android_id");
        }
    }

    private static String b() throws NoSuchAlgorithmException {
        SecureRandom secureRandom = new SecureRandom();
        KeyGenerator keyGenerator = KeyGenerator.getInstance("AES");
        try {
            keyGenerator.init(256, secureRandom);
        } catch (Exception e) {
            try {
                keyGenerator.init(192, secureRandom);
            } catch (Exception e2) {
                keyGenerator.init(128, secureRandom);
            }
        }
        return Base64.encodeToString(keyGenerator.generateKey().getEncoded(), 3);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static String b(String str) {
        if (str != null && str.length() != 0) {
            try {
                Cipher cipher = Cipher.getInstance("AES", "BC");
                cipher.init(1, new SecretKeySpec(b, "AES"));
                return Base64.encodeToString(cipher.doFinal(str.getBytes("UTF-8")), 3);
            } catch (Exception e) {
                return null;
            }
        }
        return str;
    }

    private static String c(String str) {
        if (str != null && str.length() != 0) {
            try {
                Cipher cipher = Cipher.getInstance("AES", "BC");
                cipher.init(2, new SecretKeySpec(b, "AES"));
                return new String(cipher.doFinal(Base64.decode(str, 3)), "UTF-8");
            } catch (Exception e) {
                return null;
            }
        }
        return str;
    }

    @Override // android.content.SharedPreferences
    public Map getAll() {
        Map<String, ?> all = a.getAll();
        HashMap map = new HashMap(all.size());
        for (Map.Entry<String, ?> entry : all.entrySet()) {
            try {
                map.put(c(entry.getKey()), c(entry.getValue().toString()));
            } catch (Exception e) {
            }
        }
        return map;
    }

    @Override // android.content.SharedPreferences
    public String getString(String str, String str2) {
        String string = a.getString(b(str), null);
        return string != null ? c(string) : str2;
    }

    @Override // android.content.SharedPreferences
    @TargetApi(11)
    public Set getStringSet(String str, Set set) {
        Set<String> stringSet = a.getStringSet(b(str), null);
        if (stringSet != null) {
            set = new HashSet(stringSet.size());
            Iterator<String> it = stringSet.iterator();
            while (it.hasNext()) {
                set.add(c(it.next()));
            }
        }
        return set;
    }

    @Override // android.content.SharedPreferences
    public int getInt(String str, int i) {
        String string = a.getString(b(str), null);
        if (string == null) {
            return i;
        }
        try {
            return Integer.parseInt(c(string));
        } catch (NumberFormatException e) {
            throw new ClassCastException(e.getMessage());
        }
    }

    @Override // android.content.SharedPreferences
    public long getLong(String str, long j) {
        String string = a.getString(b(str), null);
        if (string == null) {
            return j;
        }
        try {
            return Long.parseLong(c(string));
        } catch (NumberFormatException e) {
            throw new ClassCastException(e.getMessage());
        }
    }

    @Override // android.content.SharedPreferences
    public float getFloat(String str, float f) {
        String string = a.getString(b(str), null);
        if (string == null) {
            return f;
        }
        try {
            return Float.parseFloat(c(string));
        } catch (NumberFormatException e) {
            throw new ClassCastException(e.getMessage());
        }
    }

    @Override // android.content.SharedPreferences
    public boolean getBoolean(String str, boolean z) {
        String string = a.getString(b(str), null);
        if (string == null) {
            return z;
        }
        try {
            return Boolean.parseBoolean(c(string));
        } catch (NumberFormatException e) {
            throw new ClassCastException(e.getMessage());
        }
    }

    @Override // android.content.SharedPreferences
    public boolean contains(String str) {
        return a.contains(b(str));
    }

    @Override // android.content.SharedPreferences
    public void registerOnSharedPreferenceChangeListener(SharedPreferences.OnSharedPreferenceChangeListener onSharedPreferenceChangeListener) {
        a.registerOnSharedPreferenceChangeListener(onSharedPreferenceChangeListener);
    }

    @Override // android.content.SharedPreferences
    public void unregisterOnSharedPreferenceChangeListener(SharedPreferences.OnSharedPreferenceChangeListener onSharedPreferenceChangeListener) {
        a.unregisterOnSharedPreferenceChangeListener(onSharedPreferenceChangeListener);
    }

    @Override // android.content.SharedPreferences
    public /* synthetic */ SharedPreferences.Editor edit() {
        return new cf((byte) 0);
    }
}