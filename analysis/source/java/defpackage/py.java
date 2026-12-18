package defpackage;

import android.content.Context;
import android.text.TextUtils;
import com.vtcmobile.gamesdk.R;

/* JADX INFO: loaded from: classes.dex */
public final class py extends pr {
    private static final int b = R.string.validator_empty;

    public py(Context context) {
        super(context, b);
    }

    @Override // defpackage.pr
    public final boolean a(String str) {
        return !TextUtils.isEmpty(str);
    }
}