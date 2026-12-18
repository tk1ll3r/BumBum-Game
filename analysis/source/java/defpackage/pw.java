package defpackage;

import android.content.Context;
import android.text.TextUtils;
import com.vtcmobile.gamesdk.R;
import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes.dex */
public final class pw extends pr {
    private String b;

    static {
        int i = R.string.validator_email;
    }

    public pw(Context context, int i) {
        super(context, i);
        this.b = "";
    }

    @Override // defpackage.pr
    public final boolean a(String str) {
        if (b(str)) {
            if (b(this.b)) {
                return Pattern.compile(".+@" + this.b).matcher(str).matches();
            }
            return Pattern.compile(".+@.+\\.[a-z]+").matcher(str).matches();
        }
        return false;
    }

    private static boolean b(String str) {
        return !TextUtils.isEmpty(str);
    }
}