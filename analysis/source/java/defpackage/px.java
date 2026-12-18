package defpackage;

import android.content.Context;
import android.text.TextUtils;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
public final class px extends pr {
    private static final int b = R.string.validator_id_passport;

    public px(Context context) {
        super(context, b);
    }

    @Override // defpackage.pr
    public final boolean a(String str) {
        return (TextUtils.equals(str, "123456789") || TextUtils.equals(str, "1234567890") || TextUtils.equals(str, "0123456789") || TextUtils.equals(str, "12345678") || TextUtils.equals(str, "1234567")) ? false : true;
    }
}